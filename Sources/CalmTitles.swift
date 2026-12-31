// Clickbait-free titles, already watched videos and members-only videos
import AppKit
import CryptoKit
import NaturalLanguage
import WebKit

// Two steps per title: here on the Mac it removes the shouting (uppercase, emoji, "!!!"); and, if someone in the DeArrow community
// wrote a better title in the same language, it uses that one.
enum SemIsca {
  static func lingua(_ s: String) -> String? {
    let r = NLLanguageRecognizer()
    r.languageConstraints = [.portuguese, .english, .spanish, .french, .italian, .german, .japanese, .korean, .simplifiedChinese, .traditionalChinese]
    r.processString(s.lowercased())
    guard let (l, certeza) = r.languageHypotheses(withMaximum: 1).first, certeza > 0.5, ![.japanese, .korean, .simplifiedChinese, .traditionalChinese].contains(l) else { return nil }   // no uppercase in these
    return l.rawValue
  }
  private static var conhecidas: [String: Bool] = [:]
  private static let dicionarios = NSSpellChecker.shared.availableLanguages
  // does the word exist in lowercase? "insano" exists, "nvidia" and "neymar" do not
  private static func existe(_ p: String, _ lingua: String) -> Bool {
    let chave = lingua + p
    if let x = conhecidas[chave] { return x }
    let d = dicionarios.first { $0 == (lingua == "pt" ? "pt_BR" : lingua) } ?? dicionarios.first { $0.hasPrefix(lingua) }
    let ok = d.map { NSSpellChecker.shared.checkSpelling(of: p, startingAt: 0, language: $0, wrap: false, inSpellDocumentWithTag: 0, wordCount: nil).location == NSNotFound } ?? true
    conhecidas[chave] = ok
    return ok
  }
  private static let siglas: Set<String> = ["NASA", "EUA", "USA", "UK", "UFC", "TV", "PC", "IA", "AI", "CEO", "FBI", "CIA", "NBA", "NFL", "GTA", "STF", "PT", "PL", "PF", "SP", "RJ", "DJ", "MC", "DIY", "CLT", "PIB", "ONU", "SUS", "FIFA", "CBF"]
  private static let regex = try! NSRegularExpression(pattern: "[\\p{L}\\p{N}][\\p{L}\\p{N}\\p{M}'’]*")
  static func semGrito(_ original: String) -> String {
    var s = String(String.UnicodeScalarView(original.unicodeScalars.filter { !($0.properties.isEmojiPresentation || $0.value == 0xFE0F || $0.value == 0x200D || (0x1F3FB...0x1F3FF).contains($0.value)) }))
    s = s.replacingOccurrences(of: "([!?])[!?]+", with: "$1", options: .regularExpression)
      .replacingOccurrences(of: "\\s{2,}", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces)
    guard !s.isEmpty else { return original }
    let ns = s as NSString
    let palavras = regex.matches(in: s, range: NSRange(location: 0, length: ns.length)).map { $0.range }
    let texto = palavras.map { ns.substring(with: $0) }
    let grita = { (p: String) in p.count >= 2 && p == p.uppercased() && p != p.lowercased() && p.rangeOfCharacter(from: .decimalDigits) == nil }
    let gritos = texto.filter(grita).count, comLetra = texto.filter { $0.rangeOfCharacter(from: .letters) != nil && $0.count >= 2 }.count
    guard gritos > 0, let l = lingua(s) else { return s }
    let tudo = gritos >= 3 && gritos * 2 > comLetra
    // People and place names that are also common words (Lula, Rosa). In all caps the Mac finds none; with
    // Title Case it finds too many. So each suspect goes through a second test: only capitalized, in the middle of calm text.
    var nomes = Set<Int>()
    if tudo {
      let escrever = { (grande: (Int) -> Bool) -> String in
        let c = NSMutableString(string: ns)
        for (i, r) in palavras.enumerated() {
          let b = texto[i].lowercased(), n = grande(i) ? b.prefix(1).uppercased() + b.dropFirst() : b
          if (n as NSString).length == r.length { c.replaceCharacters(in: r, with: n) }
        }
        return c as String
      }
      let achar = { (cs: String) -> Set<Int> in
        var o = Set<Int>(); let t = NLTagger(tagSchemes: [.nameType]); t.string = cs
        t.enumerateTags(in: cs.startIndex..<cs.endIndex, unit: .word, scheme: .nameType, options: [.omitWhitespace, .omitPunctuation]) { tag, r in
          if tag == .personalName || tag == .placeName { o.insert(NSRange(r, in: cs).location) }
          return true
        }
        return o
      }
      let comum = texto.map { existe($0.lowercased(), l) }
      let suspeitos = achar(escrever { _ in true })
      for (i, r) in palavras.enumerated() where comum[i] && texto[i].count >= 3 && suspeitos.contains(r.location) {
        if achar(escrever { $0 == i || !comum[$0] }).contains(r.location) { nomes.insert(r.location) }
      }
    }
    let saida = NSMutableString(string: ns)
    for (i, r) in palavras.enumerated().reversed() where grita(texto[i]) || (tudo && ["A", "E", "O", "É", "Y"].contains(texto[i])) {
      if siglas.contains(texto[i]) { continue }
      let p = texto[i], baixa = p.lowercased(), existente = existe(baixa, l)
      let antes = ns.substring(to: r.location).trimmingCharacters(in: .whitespaces)
      let comeco = antes.isEmpty || ".!?¡¿|:([\"“".contains(antes.last!) || antes.hasSuffix(" -")
      if p.count == 1 {   // loose article in the middle of the shouting
        if !comeco && (l != "en" || p == "A") { saida.replaceCharacters(in: r, with: baixa) }
        continue
      }
      if !tudo && !(p.count >= 4 && existente) { continue }   // loose word: only common ones (NOVO yes, NASA no)
      let nova: String
      if p == "JR" { nova = "Jr" }
      else if !existente && (p.count <= 3 || baixa.rangeOfCharacter(from: CharacterSet(charactersIn: "aeiouyáéíóúâêôãõ")) == nil) { nova = p }   // acronym: BTS, HDMI
      else if comeco || nomes.contains(r.location) || !existente { nova = baixa.prefix(1).uppercased() + baixa.dropFirst() }
      else { nova = baixa }
      saida.replaceCharacters(in: r, with: nova)
    }
    return saida as String
  }

  // ---------- original title ----------
  // YouTube translates many video titles on its own; its oEmbed returns what the channel wrote. Runs without account and without cookie.
  private static var originais: [String: String] = [:], semOriginal = Set<String>()
  private static var pedindo: [String: [(String?) -> Void]] = [:]
  static func original(_ id: String, _ pronto: @escaping (String?) -> Void) {
    if let t = originais[id] { pronto(t); return }
    if semOriginal.contains(id) { pronto(nil); return }   // private or not embeddable: the answer would be the same no
    if pedindo[id] != nil { pedindo[id]!.append(pronto); return }
    pedindo[id] = [pronto]
    guard let u = URL(string: "https://www.youtube.com/oembed?format=json&url=https%3A%2F%2Fwww.youtube.com%2Fwatch%3Fv%3D" + id) else { return }
    rede.dataTask(with: u) { d, r, _ in
      let t = d.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }?["title"] as? String
      let nega = [400, 401, 403, 404].contains((r as? HTTPURLResponse)?.statusCode ?? 0)
      DispatchQueue.main.async {
        if nega { semOriginal.insert(id) }
        if let t = t, !t.isEmpty { originais[id] = t }
        (pedindo.removeValue(forKey: id) ?? []).forEach { $0(t?.isEmpty == false ? t : nil) }
      }
    }.resume()
  }
  // title that is definitely already in a language other than the page language was not translated: do not even ask
  static func podeSerTraduzido(_ t: String, _ pagina: String) -> Bool {
    let r = NLLanguageRecognizer(); r.processString(t.lowercased())
    guard t.count > 15, !pagina.isEmpty, let (l, certeza) = r.languageHypotheses(withMaximum: 1).first else { return true }
    return certeza < 0.9 || l.rawValue.prefix(2) == pagina.lowercased().prefix(2)
  }

  // ---------- DeArrow ----------
  struct Marca { let titulo: String? }
  static var marcas: [String: Marca] = [:]
  static var esperando: [String: [(String, (Marca) -> Void)]] = [:]
  static let rede: URLSession = {
    let c = URLSessionConfiguration.ephemeral
    c.timeoutIntervalForRequest = 8; c.httpMaximumConnectionsPerHost = 6
    return URLSession(configuration: c)
  }()
  // only the beginning of the scrambled video ID goes, like in SponsorBlock: the response brings about 150 and the choice is made here
  static func marca(_ id: String, _ pronto: @escaping (Marca) -> Void) {
    if let m = marcas[id] { pronto(m); return }
    let hash = String(SHA256.hash(data: Data(id.utf8)).map { String(format: "%02x", $0) }.joined().prefix(4))
    if esperando[hash] != nil { esperando[hash]!.append((id, pronto)); return }
    esperando[hash] = [(id, pronto)]
    guard let u = URL(string: "https://sponsor.ajay.app/api/branding/\(hash)") else { return }
    rede.dataTask(with: u) { d, r, _ in
      let codigo = (r as? HTTPURLResponse)?.statusCode ?? 0
      let j = d.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
      DispatchQueue.main.async {
        for (id, pronto) in esperando.removeValue(forKey: hash) ?? [] {
          let v = j[id] as? [String: Any]
          // the list comes in quality order; the first is only valid if confirmed (API rule)
          let primeiro = { (k: String) -> [String: Any]? in
            guard let x = (v?[k] as? [[String: Any]])?.first, x["locked"] as? Bool == true || (x["votes"] as? Int ?? -1) >= 0 else { return nil }
            return x
          }
          var titulo: String?
          if let t = primeiro("titles"), t["original"] as? Bool != true, let s = t["title"] as? String {
            titulo = s.replacingOccurrences(of: "(^|\\s)>(?=\\S)", with: "$1", options: .regularExpression)
          }
          let m = Marca(titulo: titulo)
          if codigo == 200 || codigo == 404 { marcas[id] = m }   // without network it does not save: tries again later
          pronto(m)
        }
      }
    }.resume()
  }
}

extension Janela {
  // saved in reverse (with...): with nothing saved, all come enabled
  static let filtrosDeVideo = ["original": "comTraduzido", "isca": "comIsca", "vistos": "comVistos", "membros": "comMembros"]
  static func filtroLigado(_ nome: String) -> Bool { !UserDefaults.standard.bool(forKey: filtrosDeVideo[nome]!) }
  static func filtrosJSON() -> String { jsonDe(filtrosDeVideo.keys.reduce(into: [String: Bool]()) { $0[$1] = filtroLigado($1) }) }
  func mudarFiltro(_ nome: String, _ ligado: Bool) {
    UserDefaults.standard.set(!ligado, forKey: Janela.filtrosDeVideo[nome]!)
    atualizarScripts(claro: claro)
    for v in todasPaginas { v.evaluateJavaScript("window.telaFiltrosDeVideo && window.telaFiltrosDeVideo(\(Janela.filtrosJSON()))") }
  }
  // titles requested by the page: responds immediately with the shouting-free text, and again when the original title arrives
  // (what the channel wrote, without the YouTube translation) or a better one from DeArrow
  func pediuTitulos(_ d: [String: Any], de origem: WKWebView?) {
    let calma = Janela.filtroLigado("isca"), querOriginal = Janela.filtroLigado("original"), pagina = d["lingua"] as? String ?? ""
    guard calma || querOriginal, let lista = d["lista"] as? [[String: Any]] else { return }
    let mandar = { [weak origem] (r: [[String: Any]]) in
      if !r.isEmpty { origem?.evaluateJavaScript("window.telaTitulos && window.telaTitulos(\(jsonDe(r)))") }
    }
    let igual = { (a: String, b: String) -> Bool in
      let l = { (s: String) in s.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ").precomposedStringWithCompatibilityMapping }
      return l(a) == l(b)
    }
    // one title at a time, letting the app breathe between them: 30 at once would freeze the screen for up to half a second
    var fila: [(String, String)] = [], agora: [[String: Any]] = [], jaFoi = Set<String>()
    func proximo(_ i: Int) {
      if i < fila.count {
        // a better title already went: the calm version of the translated one would land over it
        let (id, t) = fila[i], calmo = jaFoi.contains(id) ? t : SemIsca.semGrito(t)
        if calmo != t, Janela.filtroLigado("isca") == calma { agora.append(["id": id, "de": t, "para": calmo]) }
      }
      if i + 1 >= fila.count || agora.count >= 5 { mandar(agora); agora = [] }
      if i + 1 < fila.count { DispatchQueue.main.async { proximo(i + 1) } }
    }
    for x in lista.prefix(200) {
      guard let id = x["id"] as? String, idDeVideoValido(id), let t = x["titulo"] as? String, !t.isEmpty, t.count < 400 else { continue }
      var base = t, melhor: String?, ultimo = ""
      let refazer = {
        var novo = base
        if calma { if let m = melhor, let l = SemIsca.lingua(m), l == SemIsca.lingua(base) { novo = m } else { novo = SemIsca.semGrito(base) } }
        guard novo != ultimo, Janela.filtroLigado("isca") == calma, Janela.filtroLigado("original") == querOriginal else { return }
        ultimo = novo; jaFoi.insert(id); mandar([["id": id, "de": t, "para": novo]])
      }
      if calma {
        fila.append((id, t))
        SemIsca.marca(id) { m in if let novo = m.titulo { melhor = novo; refazer() } }
      }
      if querOriginal, SemIsca.podeSerTraduzido(t, pagina) {
        SemIsca.original(id) { o in if let o = o, !igual(o, t) { base = o; refazer() } }
      }
    }
    proximo(0)
  }

  // ---------- already watched ----------
  // In addition to the YouTube progress bar, the app saves on this Mac the ones that passed 90% here (works without account and in groups)
  static var vistos: [String] { UserDefaults.standard.stringArray(forKey: "vistos") ?? [] }
  func anotarVisto(_ id: String) {
    guard idDeVideoValido(id), !Janela.vistos.contains(id) else { return }
    UserDefaults.standard.set(Array((Janela.vistos + [id]).suffix(1500)), forKey: "vistos")
    atualizarScripts(claro: claro)
    for v in todasPaginas { v.evaluateJavaScript("window.telaVisto && window.telaVisto('\(id)')") }
  }
}
