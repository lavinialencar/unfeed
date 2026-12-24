// Transcript of a video as a file: YouTube's captions turned into text to read, text with times, or subtitles.
// yt-dlp only says where the captions are. Machine translations stay out: YouTube refuses most of those requests.
import Foundation

enum Transcricao {
  static let formatos = [("txt", "Texto corrido, em parágrafos."), ("tempo", "Cada parágrafo com o minuto em que começa."), ("srt", "Legenda, pra usar num editor ou num player de vídeo.")]
  static func nome(_ f: String) -> String { f == "srt" ? "SRT" : f == "tempo" ? tr("TXT com tempo") : "TXT" }
  static let pergunta = "%(.{language,subtitles,automatic_captions})j"

  struct Fala { var de: Double, ate: Double, texto: String }

  // language code -> address: what the channel wrote comes first, then what YouTube heard
  static func faixas(_ d: [String: Any]) -> [(lingua: String, url: URL)] {
    let ler = { (chave: String) -> [(String, URL)] in
      ((d[chave] as? [String: Any]) ?? [:]).compactMap { k, v in
        guard k != "live_chat", let u = (v as? [[String: Any]])?.first(where: { $0["ext"] as? String == "json3" })?["url"] as? String, let url = URL(string: u) else { return nil }
        return (k, url)
      }.sorted { $0.0 < $1.0 }
    }
    let escritas = ler("subtitles").map { (lingua: $0.0, url: $0.1) }
    let ouvidas = ler("automatic_captions").filter { $0.0.hasSuffix("-orig") }.map { (lingua: String($0.0.dropLast(5)), url: $0.1) }
    return escritas + ouvidas.filter { o in !escritas.contains { base($0.lingua) == base(o.lingua) } }
  }
  static func base(_ l: String) -> String { String(l.split(separator: "-").first ?? "") }
  // without a chosen language, the one spoken in the video
  static func escolher(_ d: [String: Any], _ lingua: String?) -> URL? {
    let f = faixas(d)
    if let l = lingua { return (f.first { $0.lingua == l } ?? f.first { base($0.lingua) == base(l) })?.url }
    if let l = d["language"] as? String, let x = f.first(where: { $0.lingua == l }) ?? f.first(where: { base($0.lingua) == base(l) }) { return x.url }
    return f.first?.url
  }
  static func falas(_ d: Data) -> [Fala] {
    guard let j = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any], let e = j["events"] as? [[String: Any]] else { return [] }
    var l: [Fala] = e.compactMap { x in
      let t = ((x["segs"] as? [[String: Any]]) ?? []).compactMap { $0["utf8"] as? String }.joined().split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
      guard !t.isEmpty, let i = (x["tStartMs"] as? NSNumber)?.doubleValue else { return nil }
      return Fala(de: i / 1000, ate: (i + ((x["dDurationMs"] as? NSNumber)?.doubleValue ?? 0)) / 1000, texto: t)
    }
    // automatic captions overlap: each line ends when the next one starts
    for i in l.indices.dropLast() where l[i].ate > l[i + 1].de { l[i].ate = l[i + 1].de }
    return l
  }
  static func paragrafos(_ l: [Fala]) -> [(de: Double, texto: String)] {
    var r: [(de: Double, texto: String)] = [], atual = "", de = 0.0, antes = 0.0
    for f in l {
      let fim = ".?!…。？！".contains(atual.last ?? " ")
      if !atual.isEmpty, (atual.count > 380 && fim) || atual.count > 900 || (f.de - antes > 2.5 && atual.count > 120) { r.append((de, atual)); atual = "" }
      if atual.isEmpty { de = f.de; atual = f.texto } else { atual += " " + f.texto }
      antes = f.ate
    }
    if !atual.isEmpty { r.append((de, atual)) }
    return r
  }
  private static func relogio(_ s: Double) -> String {
    let t = Int(s), h = t / 3600
    return h > 0 ? String(format: "%d:%02d:%02d", h, t / 60 % 60, t % 60) : String(format: "%d:%02d", t / 60, t % 60)
  }
  private static func marca(_ s: Double) -> String {
    let m = Int((s * 1000).rounded())
    return String(format: "%02d:%02d:%02d,%03d", m / 3_600_000, m / 60_000 % 60, m / 1000 % 60, m % 1000)
  }
  static func montar(_ l: [Fala], _ formato: String, titulo: String, canal: String, id: String) -> String {
    if formato == "srt" { return l.enumerated().map { "\($0.offset + 1)\n\(marca($0.element.de)) --> \(marca($0.element.ate))\n\($0.element.texto)\n" }.joined(separator: "\n") }
    let topo = [titulo, canal, "https://youtu.be/" + id].filter { !$0.isEmpty }.joined(separator: "\n")
    return topo + "\n\n" + paragrafos(l).map { formato == "tempo" ? "[\(relogio($0.de))] \($0.texto)" : $0.texto }.joined(separator: "\n\n") + "\n"
  }
}
