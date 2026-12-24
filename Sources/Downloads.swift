// Downloads: the cover, the video or only the sound, with a list that shows what is on the way.
// The work is done by yt-dlp, a separate free program that is not part of Unfeed: the app looks for it on this Mac
// and, when it is missing, offers to install it. One download at a time; the list survives quitting the app.
import AppKit
import WebKit

struct Baixa: Codable, Equatable {
  enum Fase: String, Codable { case espera, baixando, juntando, pronta, falhou }
  var chave = UUID().uuidString
  var id: String, titulo: String, canal: String
  var som: Bool, formato: String   // video: height ("1080"); sound: "m4a" or "mp3"; cover: "capa"
  var pasta: String
  var fase = Fase.espera, parte = 0.0, arquivo: String? = nil, motivo: String? = nil
  var nomeDoFormato: String { formato == "capa" ? tr("Capa") : som ? formato.uppercased() : (formato == "2160" ? "4K" : formato + "p") }
}

// yt-dlp and the programs it calls
enum Ferramenta {
  static let pastas = ["/opt/homebrew/bin", "/usr/local/bin", NSHomeDirectory() + "/.local/bin", "/opt/local/bin", "/usr/bin", "/bin"]
  static var falsa = false   // test mode: acts as if nothing were installed
  static func achar(_ nome: String) -> String? {
    if falsa { return nil }
    return pastas.map { $0 + "/" + nome }.first { FileManager.default.isExecutableFile(atPath: $0) }
  }
  static var pronta: Bool { achar("yt-dlp") != nil && achar("ffmpeg") != nil }
  static var ambiente: [String: String] {
    var a = ProcessInfo.processInfo.environment
    a["PATH"] = pastas.joined(separator: ":"); a["PYTHONUNBUFFERED"] = "1"; a["LC_ALL"] = "en_US.UTF-8"
    return a
  }
  // runs a program and hands over each line; the end arrives on the main thread
  @discardableResult
  static func rodar(_ programa: String, _ args: [String], linha: @escaping (String) -> Void = { _ in }, fim: @escaping (Int32, String, String) -> Void) -> Process? {
    let p = Process(), saida = Pipe(), erro = Pipe()
    p.executableURL = URL(fileURLWithPath: programa); p.arguments = args; p.environment = ambiente
    p.standardOutput = saida; p.standardError = erro; p.standardInput = FileHandle.nullDevice
    let fila = DispatchQueue(label: "unfeed.baixar"), grupo = DispatchGroup()
    var tudo = Data(), resto = Data(), erros = Data(), fechou = [false, false]
    // the end of the output may be announced more than once: counts only the first
    let acabou = { (i: Int) in if !fechou[i] { fechou[i] = true; grupo.leave() } }
    grupo.enter(); grupo.enter()
    saida.fileHandleForReading.readabilityHandler = { h in
      let d = h.availableData
      if d.isEmpty { h.readabilityHandler = nil }
      fila.async {
        if d.isEmpty { acabou(0); return }
        tudo.append(d); resto.append(d)
        while let n = resto.firstIndex(of: 10) {
          let l = String(decoding: resto[resto.startIndex..<n], as: UTF8.self); resto = Data(resto[resto.index(after: n)...])
          DispatchQueue.main.async { linha(l) }
        }
      }
    }
    erro.fileHandleForReading.readabilityHandler = { h in
      let d = h.availableData
      if d.isEmpty { h.readabilityHandler = nil }
      fila.async { if d.isEmpty { acabou(1) } else { erros.append(d) } }
    }
    grupo.enter(); p.terminationHandler = { _ in grupo.leave() }
    do { try p.run() } catch { DispatchQueue.main.async { fim(-1, "", error.localizedDescription) }; return nil }
    grupo.notify(queue: fila) {
      let s = String(decoding: tudo, as: UTF8.self), e = String(decoding: erros, as: UTF8.self)
      DispatchQueue.main.async { fim(p.terminationStatus, s, e) }
    }
    return p
  }
}

final class Baixas {
  static let unica = Baixas()
  private(set) var itens: [Baixa] = []
  var aoMudar: (() -> Void)?
  var aoTerminar: ((Baixa) -> Void)?
  private var processo: Process?, atual: String?
  var emCurso: Int { itens.filter { [.espera, .baixando, .juntando].contains($0.fase) }.count }

  init() {
    if let d = UserDefaults.standard.data(forKey: "baixas"), let l = try? JSONDecoder().decode([Baixa].self, from: d) {
      itens = l.map { var b = $0; if b.fase == .baixando || b.fase == .juntando { b.fase = .espera; b.parte = 0 }; return b }
    }
  }
  private func mudou(guardar: Bool = true) {
    if guardar { UserDefaults.standard.set(try? JSONEncoder().encode(itens), forKey: "baixas") }
    aoMudar?()
  }
  private func trocar(_ chave: String, guardar: Bool = true, _ f: (inout Baixa) -> Void) {
    guard let i = itens.firstIndex(where: { $0.chave == chave }) else { return }
    f(&itens[i]); mudou(guardar: guardar)
  }
  static var pastaPadrao: String {
    if let p = UserDefaults.standard.string(forKey: "pastaBaixar"), FileManager.default.fileExists(atPath: p) { return p }
    return FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first?.path ?? NSHomeDirectory()
  }
  func por(_ novas: [Baixa]) {
    for n in novas where !itens.contains(where: { $0.id == n.id && $0.formato == n.formato && $0.pasta == n.pasta && [.espera, .baixando, .juntando].contains($0.fase) }) {
      itens.removeAll { $0.id == n.id && $0.formato == n.formato && $0.pasta == n.pasta }
      itens.append(n)
    }
    mudou(); andar()
  }
  func tentarDeNovo(_ chave: String) { trocar(chave) { $0.fase = .espera; $0.parte = 0; $0.motivo = nil }; andar() }
  // also stops it when it is the one on the way; the finished file is never touched
  func tirar(_ chave: String) {
    itens.removeAll { $0.chave == chave }
    if atual == chave { processo?.interrupt() }
    try? FileManager.default.removeItem(at: Baixas.obra(chave))
    mudou()
  }
  func limparProntas() { itens.removeAll { $0.fase == .pronta || $0.fase == .falhou }; mudou() }
  func parar() { processo?.interrupt() }   // quitting: what was on the way continues next time

  // unfinished pieces stay out of the user's folder
  static func obra(_ chave: String) -> URL {
    FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(Bundle.main.bundleIdentifier ?? "unfeed").appendingPathComponent("baixando").appendingPathComponent(chave)
  }
  static func argumentos(_ b: Baixa) -> [String] {
    var a = ["--ignore-config", "--no-playlist", "--no-warnings", "--newline", "--progress", "--no-simulate", "--no-mtime", "--embed-metadata",
             "--progress-template", "download:PARTE|%(progress._percent_str)s|%(info.vcodec)s", "--progress-template", "postprocess:JUNTANDO",
             "--print", "after_move:ARQUIVO|%(filepath)s", "-P", "home:" + b.pasta, "-P", "temp:" + obra(b.chave).path]
    if b.som {
      a += ["-f", b.formato == "m4a" ? "ba[ext=m4a]/ba/b" : "ba/b", "-x", "--audio-format", b.formato, "--audio-quality", "0", "-o", "%(title).150B.%(ext)s"]
    } else {
      // H.264 and AAC open in QuickTime and on the iPhone; above 1080p YouTube only has other formats
      a += ["-f", "bv*+ba/b", "-S", "res:\(b.formato),vcodec:h264,acodec:aac", "--merge-output-format", "mp4", "-o", "%(title).150B (\(b.nomeDoFormato)).%(ext)s"]
    }
    return a + ["--", "https://www.youtube.com/watch?v=" + b.id]
  }
  static func explicar(_ erro: String) -> String {
    let e = erro.lowercased()
    for (pista, texto) in [("confirm your age", "Vídeo com restrição de idade."), ("not a bot", "O YouTube pediu uma confirmação. Tente mais tarde."),
                           ("members-only", "Vídeo só para membros."), ("available to this channel's members", "Vídeo só para membros."), ("private video", "Vídeo privado."),
                           ("no space left", "Sem espaço no disco."), ("permission denied", "O Unfeed não pode gravar nessa pasta."), ("operation not permitted", "O Unfeed não pode gravar nessa pasta."),
                           ("live event", "A transmissão ainda não terminou."), ("premieres in", "O vídeo ainda não estreou."), ("unavailable", "Vídeo indisponível."),
                           ("unable to download webpage", "Sem conexão com o YouTube."), ("failed to resolve", "Sem conexão com o YouTube.")] where e.contains(pista) { return tr(texto) }
    return tr("Não deu certo. Se repetir, atualize o yt-dlp.")
  }
  func andar() {
    guard atual == nil, let b = itens.first(where: { $0.fase == .espera }) else { return }
    if b.formato == "capa" { baixarCapa(b); return }
    guard let programa = Ferramenta.achar("yt-dlp") else { trocar(b.chave) { $0.fase = .falhou; $0.motivo = tr("Falta o yt-dlp neste Mac.") }; andar(); return }
    atual = b.chave
    trocar(b.chave) { $0.fase = .baixando }
    var arquivo: String?
    // picture and sound come in two goes: the picture fills most of the bar, the sound the rest
    var fez = 0.0
    processo = Ferramenta.rodar(programa, Baixas.argumentos(b), linha: { [weak self] l in
      let p = l.components(separatedBy: "|")
      if p[0] == "PARTE", p.count > 2, let n = Double(p[1].trimmingCharacters(in: CharacterSet(charactersIn: " %"))) {
        let soSom = p[2] == "none"
        let v = b.som ? n / 100 : soSom ? 0.9 + n / 1000 : n / 100 * 0.9
        if v >= fez + 0.005 || v >= 1 { fez = max(fez, v); self?.trocar(b.chave, guardar: false) { $0.fase = .baixando; $0.parte = fez } }
      } else if l.hasPrefix("JUNTANDO") { self?.trocar(b.chave, guardar: false) { $0.fase = .juntando; $0.parte = 1 } }
      else if p[0] == "ARQUIVO" { arquivo = p.dropFirst().joined(separator: "|") }
    }, fim: { [weak self] codigo, _, erro in
      guard let self = self else { return }
      self.atual = nil; self.processo = nil
      if self.itens.contains(where: { $0.chave == b.chave }) {
        if codigo == 0, let f = arquivo, FileManager.default.fileExists(atPath: f) {
          self.trocar(b.chave) { $0.fase = .pronta; $0.parte = 1; $0.arquivo = f }
        } else {
          NSLog("unfeed: download failed (\(codigo)): \(erro.suffix(600))")
          self.trocar(b.chave) { $0.fase = .falhou; $0.motivo = Baixas.explicar(erro) }
        }
        try? FileManager.default.removeItem(at: Baixas.obra(b.chave))
        if let x = self.itens.first(where: { $0.chave == b.chave }) { self.aoTerminar?(x) }
      }
      self.andar()
    })
  }
  // the largest cover YouTube has; small videos only have the smaller one
  private func baixarCapa(_ b: Baixa) {
    atual = b.chave; trocar(b.chave) { $0.fase = .baixando }
    var nomes = ["maxresdefault", "sddefault", "hqdefault"]
    func tentar() {
      guard !nomes.isEmpty, let u = URL(string: "https://i.ytimg.com/vi/\(b.id)/\(nomes.removeFirst()).jpg") else { acabar(nil, tr("Sem conexão com o YouTube.")); return }
      URLSession.shared.dataTask(with: u) { d, r, _ in
        DispatchQueue.main.async {
          guard let d = d, (r as? HTTPURLResponse)?.statusCode == 200, NSImage(data: d) != nil else { tentar(); return }
          let limpo = String(b.titulo.map { "/:\\\n".contains($0) ? "-" : $0 }.prefix(120)).trimmingCharacters(in: CharacterSet(charactersIn: " ."))
          let base = limpo.isEmpty ? b.id : limpo, pasta = URL(fileURLWithPath: b.pasta)
          var alvo = pasta.appendingPathComponent(base + ".jpg"), n = 2
          while FileManager.default.fileExists(atPath: alvo.path) {
            if (try? Data(contentsOf: alvo)) == d { acabar(alvo.path, nil); return }
            alvo = pasta.appendingPathComponent("\(base) \(n).jpg"); n += 1
          }
          do { try d.write(to: alvo, options: .atomic); acabar(alvo.path, nil) } catch { acabar(nil, tr("O Unfeed não pode gravar nessa pasta.")) }
        }
      }.resume()
    }
    func acabar(_ f: String?, _ motivo: String?) {
      atual = nil
      trocar(b.chave) { $0.fase = f == nil ? .falhou : .pronta; $0.parte = 1; $0.arquivo = f; $0.motivo = motivo }
      if let x = itens.first(where: { $0.chave == b.chave }) { aoTerminar?(x) }
      andar()
    }
    tentar()
  }
}

// ---------- the window that asks: video or sound, quality, folder ----------
final class PedidoDeBaixa: NSObject {
  let videos: [(id: String, titulo: String, canal: String)]
  weak var dono: Janela?
  // the window is as tall as what it says: the note takes one line or two
  private func acertarAltura() {
    guard let v = janela.contentView else { return }
    v.layoutSubtreeIfNeeded()
    janela.setContentSize(NSSize(width: 460, height: v.fittingSize.height))
  }
  let janela = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 460, height: 300), styleMask: [.titled], backing: .buffered, defer: true)
  private let tipo = NSSegmentedControl(labels: [tr("Vídeo"), tr("Só o som")], trackingMode: .selectOne, target: nil, action: nil)
  private let qualidade = NSPopUpButton(), recado = NSTextField(wrappingLabelWithString: "")
  private let pasta = NSButton(title: "", target: nil, action: nil), baixar = NSButton(title: tr("Baixar"), target: nil, action: nil), cancelar = NSButton(title: tr("Cancelar"), target: nil, action: nil)
  private let roda = NSProgressIndicator()
  private var caminho = Baixas.pastaPadrao, consulta: Process?
  private var alturas: [Int]?, tamanhos: [String: Double] = [:]
  private static let todas = [("2160", "4K"), ("1440", "1440p"), ("1080", "1080p"), ("720", "720p"), ("480", "480p"), ("360", "360p")]

  init(_ v: [(id: String, titulo: String, canal: String)], dono: Janela) {
    videos = v; self.dono = dono; super.init(); montar()
  }
  private func montar() {
    let u = UserDefaults.standard
    tipo.selectedSegment = u.bool(forKey: "baixarSom") ? 1 : 0
    for c in [tipo, qualidade, pasta, baixar, cancelar] as [NSControl] { c.target = self }
    tipo.action = #selector(mudouTipo); qualidade.action = #selector(mudouQualidade); pasta.action = #selector(escolherPasta); baixar.action = #selector(confirmar); cancelar.action = #selector(fechar)
    pasta.bezelStyle = .rounded; baixar.bezelStyle = .rounded; cancelar.bezelStyle = .rounded
    baixar.keyEquivalent = "\r"; cancelar.keyEquivalent = "\u{1b}"
    pasta.imagePosition = .imageLeading; pasta.alignment = .left; pasta.lineBreakMode = .byTruncatingMiddle
    let topo = NSTextField(labelWithString: videos.count == 1 ? tr("Baixar vídeo") : String(format: tr("Baixar %d vídeos"), videos.count))
    topo.font = .systemFont(ofSize: 15, weight: .semibold)
    let nome = NSTextField(wrappingLabelWithString: videos.count == 1 ? videos[0].titulo : videos.prefix(3).map { $0.titulo }.joined(separator: "\n") + (videos.count > 3 ? "\n" + String(format: tr("e mais %d"), videos.count - 3) : ""))
    nome.textColor = .secondaryLabelColor; nome.isSelectable = false; nome.maximumNumberOfLines = videos.count == 1 ? 2 : 4; nome.preferredMaxLayoutWidth = 412
    if videos.count > 1 { nome.cell?.lineBreakMode = .byTruncatingTail; nome.stringValue = nome.stringValue.components(separatedBy: "\n").map { $0.count > 58 ? $0.prefix(57) + "…" : $0 }.joined(separator: "\n") }
    recado.font = .systemFont(ofSize: 11); recado.textColor = .secondaryLabelColor; recado.isSelectable = false; recado.preferredMaxLayoutWidth = 412
    roda.style = .spinning; roda.controlSize = .small; roda.isDisplayedWhenStopped = false
    let r = { (t: String) -> NSTextField in let l = NSTextField(labelWithString: tr(t)); l.alignment = .right; l.textColor = .secondaryLabelColor; return l }
    let grade = NSGridView(views: [[r("Tipo"), tipo], [r("Qualidade"), qualidade], [r("Pasta"), pasta]])
    grade.rowSpacing = 16; grade.columnSpacing = 12; grade.rowAlignment = .none; grade.yPlacement = .center; grade.column(at: 0).xPlacement = .trailing
    // keeps the rows together even when the note below takes two lines
    for o in [NSLayoutConstraint.Orientation.horizontal, .vertical] { grade.setContentHuggingPriority(.required, for: o) }
    grade.setContentCompressionResistancePriority(.required, for: .vertical)
    for i in 0..<3 {
      grade.row(at: i).yPlacement = .center
      grade.cell(atColumnIndex: 0, rowIndex: i).contentView?.setContentHuggingPriority(.required, for: .vertical)
    }
    for v in [tipo, qualidade, pasta] as [NSView] { v.setContentCompressionResistancePriority(.required, for: .vertical) }
    grade.column(at: 0).width = 78
    recado.setContentHuggingPriority(.required, for: .vertical); nome.setContentHuggingPriority(.required, for: .vertical)
    qualidade.widthAnchor.constraint(equalToConstant: 322).isActive = true; pasta.widthAnchor.constraint(equalToConstant: 322).isActive = true
    let vao = NSView(); vao.setContentHuggingPriority(.init(1), for: .horizontal)
    let pe = NSStackView(views: [roda, vao, cancelar, baixar]); pe.spacing = 10
    let pilha = NSStackView(views: [topo, nome, grade, recado, pe])
    pilha.orientation = .vertical; pilha.alignment = .leading; pilha.spacing = 14; pilha.setCustomSpacing(6, after: topo); pilha.setCustomSpacing(20, after: recado)
    pilha.edgeInsets = NSEdgeInsets(top: 22, left: 24, bottom: 20, right: 24); pilha.translatesAutoresizingMaskIntoConstraints = false
    let v = NSView(); v.addSubview(pilha); janela.contentView = v
    NSLayoutConstraint.activate([pilha.topAnchor.constraint(equalTo: v.topAnchor), pilha.bottomAnchor.constraint(equalTo: v.bottomAnchor), pilha.leadingAnchor.constraint(equalTo: v.leadingAnchor), pilha.trailingAnchor.constraint(equalTo: v.trailingAnchor),
                                 v.widthAnchor.constraint(equalToConstant: 460), pe.widthAnchor.constraint(equalToConstant: 412)])
    pintar()
  }
  private var som: Bool { tipo.selectedSegment == 1 }
  private func pintar() {
    let u = UserDefaults.standard, falta = !Ferramenta.pronta
    qualidade.removeAllItems()
    let lista = som ? [("m4a", tr("M4A, o som original")), ("mp3", tr("MP3, abre em qualquer lugar"))]
      : PedidoDeBaixa.todas.filter { a in alturas.map { $0.contains { h in String(h) == a.0 } } ?? true }
    for (k, n) in lista {
      let mb = tamanhos[k].map { $0 >= 1000 ? String(format: "%.1f GB", $0 / 1000).replacingOccurrences(of: ".", with: tr(",")) : "\(Int(max(1, $0.rounded()))) MB" }
      qualidade.addItem(withTitle: n + (mb.map { "  (" + $0 + ")" } ?? "")); qualidade.lastItem?.representedObject = k
    }
    let quer = u.string(forKey: som ? "baixarFormatoSom" : "baixarAltura") ?? (som ? "m4a" : "1080")
    // the chosen height may not exist in this video: takes the closest one below
    let i = lista.firstIndex { $0.0 == quer } ?? (som ? 0 : lista.firstIndex { (Int($0.0) ?? 0) <= (Int(quer) ?? 1080) } ?? max(0, lista.count - 1))
    qualidade.selectItem(at: i)
    pasta.title = " " + FileManager.default.displayName(atPath: caminho); pasta.toolTip = caminho
    let img = NSWorkspace.shared.icon(forFile: caminho); img.size = NSSize(width: 16, height: 16); pasta.image = img
    for c in [tipo, qualidade, pasta] as [NSControl] { c.isEnabled = !falta }
    if falta {
      let temBrew = Ferramenta.achar("brew") != nil
      recado.stringValue = tr("Pra baixar vídeos, o Unfeed usa o yt-dlp e o ffmpeg, dois programas gratuitos que não vêm com ele.") + " " + tr(temBrew ? "Instalo os dois pelo Homebrew, só desta vez." : "Copie o comando, cole no Terminal e volte aqui.")
      acertarAltura()
      baixar.title = tr(temBrew ? "Instalar" : "Copiar comando")
    } else {
      baixar.title = tr("Baixar")
      let alta = ["2160", "1440"].contains(qualidade.selectedItem?.representedObject as? String ?? "")
      recado.stringValue = !som && alta ? tr("Acima de 1080p o vídeo pode não abrir no QuickTime. Abre no IINA e no VLC.") : tr("Baixe só o que você tem direito de guardar.")
      acertarAltura()
    }
  }
  func abrir() {
    guard let w = dono?.window else { return }
    if !Janela.testando { w.beginSheet(janela) }
    buscarTamanhos()
  }
  // which heights this video has, and how big each one gets
  private func buscarTamanhos() {
    guard videos.count == 1, Ferramenta.pronta, let p = Ferramenta.achar("yt-dlp") else { return }
    roda.startAnimation(nil)
    consulta = Ferramenta.rodar(p, ["--ignore-config", "--no-playlist", "--no-warnings", "-O", "%(formats.:.{height,width,vcodec,acodec,ext,filesize,filesize_approx,abr})j", "--", "https://www.youtube.com/watch?v=" + videos[0].id]) { [weak self] c, s, _ in
      guard let self = self else { return }
      self.roda.stopAnimation(nil); self.consulta = nil
      guard c == 0, let f = (try? JSONSerialization.jsonObject(with: Data(s.utf8))) as? [[String: Any]] else { return }
      self.lerFormatos(f)
    }
  }
  func lerFormatos(_ f: [[String: Any]]) {
    let n = { (x: Any?) -> Double in (x as? NSNumber)?.doubleValue ?? 0 }, peso = { (x: [String: Any]) -> Double in let a = n(x["filesize"]); return (a > 0 ? a : n(x["filesize_approx"])) / 1_000_000 }
    let imagens = f.filter { ($0["vcodec"] as? String ?? "none") != "none" && n($0["height"]) > 0 }
    let sons = f.filter { ($0["vcodec"] as? String ?? "none") == "none" && ($0["acodec"] as? String ?? "none") != "none" }
    // vertical video: "1080p" is the short side
    let lado = { (x: [String: Any]) -> Int in Int(min(n(x["height"]), n(x["width"]) > 0 ? n(x["width"]) : n(x["height"]))) }
    guard !imagens.isEmpty else { return }
    let deSom = sons.filter { ($0["ext"] as? String) == "m4a" }.map(peso).max() ?? sons.map(peso).max() ?? 0
    var achadas: [Int] = []
    for (k, _) in PedidoDeBaixa.todas {
      let h = Int(k)!, destas = imagens.filter { abs(lado($0) - h) <= h / 12 }
      guard !destas.isEmpty else { continue }
      achadas.append(h)
      let h264 = destas.filter { ($0["vcodec"] as? String ?? "").hasPrefix("avc1") }, p = (h264.isEmpty ? destas : h264).map(peso).max() ?? 0
      if p > 0 { tamanhos[k] = p + deSom }
    }
    if deSom > 0 { tamanhos["m4a"] = deSom }
    if !achadas.isEmpty { alturas = achadas }
    let antes = qualidade.selectedItem?.representedObject as? String
    pintar()
    if let a = antes, let i = qualidade.itemArray.firstIndex(where: { $0.representedObject as? String == a }) { qualidade.selectItem(at: i) }
  }
  @objc private func mudouTipo() { UserDefaults.standard.set(som, forKey: "baixarSom"); pintar() }
  @objc private func mudouQualidade() {
    if let k = qualidade.selectedItem?.representedObject as? String { UserDefaults.standard.set(k, forKey: som ? "baixarFormatoSom" : "baixarAltura") }
    pintar()
  }
  @objc private func escolherPasta() {
    let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = false; p.canCreateDirectories = true; p.directoryURL = URL(fileURLWithPath: caminho); p.prompt = tr("Escolher")
    p.beginSheetModal(for: janela) { [weak self] r in if r == .OK, let u = p.url { self?.mudarPasta(u.path) } }
  }
  func mudarPasta(_ c: String) { caminho = c; UserDefaults.standard.set(c, forKey: "pastaBaixar"); pintar() }
  @objc func confirmar() {
    if !Ferramenta.pronta { instalar(); return }
    let formato = qualidade.selectedItem?.representedObject as? String ?? "1080", s = som, c = caminho
    fechar()
    dono?.baixar(videos.map { Baixa(id: $0.id, titulo: $0.titulo, canal: $0.canal, som: s, formato: formato, pasta: c) })
  }
  private func instalar() {
    let comando = "brew install yt-dlp ffmpeg"
    guard let brew = Ferramenta.achar("brew") else { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(comando, forType: .string); defer { acertarAltura() }; recado.stringValue = tr("Copiado. Cole no Terminal e, quando terminar, abra esta janela de novo.") + "\n" + comando; return }
    baixar.isEnabled = false; roda.startAnimation(nil); recado.stringValue = tr("Instalando. Leva alguns minutos."); acertarAltura()
    Ferramenta.rodar(brew, ["install", "yt-dlp", "ffmpeg"]) { [weak self] _, _, _ in
      guard let self = self else { return }
      self.baixar.isEnabled = true; self.roda.stopAnimation(nil); self.pintar()
      if Ferramenta.pronta { self.buscarTamanhos() } else { self.recado.stringValue = tr("Não consegui instalar. No Terminal, rode:") + " " + comando }
    }
  }
  @objc func fechar() {
    consulta?.interrupt(); consulta = nil
    janela.sheetParent?.endSheet(janela); janela.orderOut(nil); dono?.pedidoDeBaixa = nil
  }
  // test mode: chooses without a mouse
  func escolher(_ s: Bool, _ k: String) { tipo.selectedSegment = s ? 1 : 0; mudouTipo(); if let i = qualidade.itemArray.firstIndex(where: { $0.representedObject as? String == k }) { qualidade.selectItem(at: i); mudouQualidade() } }
  var resumo: String { "\(som ? "som" : "video") [\(qualidade.itemTitles.joined(separator: " | "))] = \(qualidade.titleOfSelectedItem ?? "-") pasta=\(caminho) botao=\(baixar.title) recado=\(recado.stringValue)" }
}

// ---------- the list of downloads (popover on the toolbar button) ----------
final class ListaBaixas: NSViewController, NSTableViewDataSource, NSTableViewDelegate {
  weak var dono: Janela?
  let tabela = NSTableView(), titulo = NSTextField(labelWithString: ""), limpar = NSButton(title: tr("Limpar"), target: nil, action: nil)
  private var chaves: [String] = [], capas: [String: NSImage] = [:]

  override func loadView() {
    let v = NSView(frame: NSRect(x: 0, y: 0, width: 380, height: 340))
    titulo.font = .systemFont(ofSize: 15, weight: .semibold); titulo.frame = NSRect(x: 16, y: 306, width: 240, height: 22)
    limpar.bezelStyle = .rounded; limpar.controlSize = .small; limpar.target = self; limpar.action = #selector(limparTudo); limpar.frame = NSRect(x: 296, y: 304, width: 70, height: 24)
    let rolagem = NSScrollView(frame: NSRect(x: 0, y: 0, width: 380, height: 296)); rolagem.hasVerticalScroller = true; rolagem.drawsBackground = false
    let col = NSTableColumn(identifier: .init("item")); col.width = 380
    tabela.addTableColumn(col); tabela.headerView = nil; tabela.rowHeight = 64; tabela.backgroundColor = .clear; tabela.style = .plain; tabela.selectionHighlightStyle = .none; tabela.intercellSpacing = .zero
    tabela.dataSource = self; tabela.delegate = self; tabela.target = self; tabela.doubleAction = #selector(abrirArquivo)
    rolagem.documentView = tabela; [titulo, limpar, rolagem].forEach(v.addSubview); view = v
  }
  func recarregar() {
    let l = Baixas.unica.itens, n = Baixas.unica.emCurso
    titulo.stringValue = tr("Downloads") + (n == 0 ? "" : " (\(n))"); limpar.isHidden = !l.contains { $0.fase == .pronta || $0.fase == .falhou }
    let novas = l.map { $0.chave }
    if novas != chaves { chaves = novas; tabela.reloadData(); return }
    for (i, b) in l.enumerated() { (tabela.view(atColumn: 0, row: i, makeIfNecessary: false) as? LinhaBaixa)?.pintar(b) }
  }
  func numberOfRows(in t: NSTableView) -> Int { chaves.count }
  func tableView(_ t: NSTableView, viewFor c: NSTableColumn?, row: Int) -> NSView? {
    guard Baixas.unica.itens.indices.contains(row) else { return nil }
    let b = Baixas.unica.itens[row], l = LinhaBaixa(b)
    if let i = capas[b.id] { l.capa.image = i } else if let u = URL(string: "https://i.ytimg.com/vi/\(b.id)/mqdefault.jpg") {
      URLSession.shared.dataTask(with: u) { [weak self, weak l] d, _, _ in
        guard let i = d.flatMap(NSImage.init(data:)) else { return }
        DispatchQueue.main.async { self?.capas[b.id] = i; l?.capa.image = i }
      }.resume()
    }
    return l
  }
  @objc private func limparTudo() { Baixas.unica.limparProntas() }
  @objc private func abrirArquivo() {
    let r = tabela.clickedRow; guard Baixas.unica.itens.indices.contains(r), let f = Baixas.unica.itens[r].arquivo, !Janela.testando else { return }
    NSWorkspace.shared.open(URL(fileURLWithPath: f))
  }
}
final class LinhaBaixa: NSView {
  let capa = NSImageView(frame: NSRect(x: 16, y: 8, width: 85, height: 48)), estado = NSTextField(labelWithString: ""), barra = NSProgressIndicator()
  private let chave: String
  private var acao = NSButton(), tirar: BotaoTirar!
  init(_ b: Baixa) {
    chave = b.chave
    super.init(frame: NSRect(x: 0, y: 0, width: 380, height: 64))
    capa.imageScaling = .scaleProportionallyUpOrDown; capa.wantsLayer = true; capa.layer?.cornerRadius = 6; capa.layer?.masksToBounds = true
    let t = NSTextField(labelWithString: b.titulo); t.font = .systemFont(ofSize: 12.5, weight: .medium); t.lineBreakMode = .byTruncatingTail; t.toolTip = b.titulo; t.frame = NSRect(x: 111, y: 38, width: 188, height: 17)
    estado.font = .systemFont(ofSize: 11); estado.textColor = .secondaryLabelColor; estado.lineBreakMode = .byTruncatingTail; estado.frame = NSRect(x: 111, y: 20, width: 188, height: 16)
    barra.isIndeterminate = false; barra.minValue = 0; barra.maxValue = 1; barra.controlSize = .small; barra.frame = NSRect(x: 111, y: 6, width: 188, height: 10)
    acao.isBordered = false; acao.imagePosition = .imageOnly; acao.contentTintColor = .secondaryLabelColor; acao.target = self; acao.action = #selector(agir); acao.frame = NSRect(x: 304, y: 16, width: 32, height: 32)
    tirar = BotaoTirar(image: NSImage(systemSymbolName: "xmark", accessibilityDescription: tr("Tirar da lista"))!, target: self, action: #selector(sair)); tirar.frame = NSRect(x: 336, y: 16, width: 32, height: 32)
    [capa, t, estado, barra, acao, tirar].forEach(addSubview)
    pintar(b)
  }
  required init?(coder: NSCoder) { fatalError() }
  func pintar(_ b: Baixa) {
    let f = b.nomeDoFormato, onde = FileManager.default.displayName(atPath: b.pasta)
    switch b.fase {
    case .espera: estado.stringValue = f + "  " + tr("Na espera")
    case .baixando: estado.stringValue = f + "  \(Int(b.parte * 100))%"
    case .juntando: estado.stringValue = f + "  " + tr("Finalizando")
    case .pronta: estado.stringValue = f + "  " + String(format: tr("Em %@"), onde)
    case .falhou: estado.stringValue = b.motivo ?? tr("Não deu certo")
    }
    estado.toolTip = estado.stringValue
    estado.textColor = b.fase == .falhou ? .systemRed : .secondaryLabelColor
    barra.isHidden = b.fase != .baixando && b.fase != .juntando; barra.doubleValue = b.parte
    let (s, d) = b.fase == .pronta ? ("magnifyingglass", tr("Mostrar no Finder")) : ("arrow.clockwise", tr("Tentar de novo"))
    acao.isHidden = b.fase != .pronta && b.fase != .falhou; acao.image = NSImage(systemSymbolName: s, accessibilityDescription: d); acao.toolTip = d
    tirar.toolTip = b.fase == .pronta || b.fase == .falhou ? tr("Tirar da lista") : tr("Cancelar")
  }
  @objc func agir() {
    guard let b = Baixas.unica.itens.first(where: { $0.chave == chave }) else { return }
    if b.fase == .pronta, let f = b.arquivo { if !Janela.testando { NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: f)]) } } else { Baixas.unica.tentarDeNovo(chave) }
  }
  @objc func sair() { Baixas.unica.tirar(chave) }
}

extension NSToolbarItem.Identifier { static let baixas = NSToolbarItem.Identifier("baixas") }

extension Janela {
  // from the page: [{id, titulo, canal}]
  static func videosPedidos(_ d: [String: Any]) -> [(id: String, titulo: String, canal: String)] {
    (d["videos"] as? [[String: Any]] ?? [d]).compactMap { v in
      guard let id = v["id"] as? String, idDeVideoValido(id) else { return nil }
      return (id, v["titulo"] as? String ?? id, v["canal"] as? String ?? "")
    }
  }
  func pedirBaixa(_ v: [(id: String, titulo: String, canal: String)]) {
    guard !v.isEmpty, pedidoDeBaixa == nil else { return }
    pedidoDeBaixa = PedidoDeBaixa(v, dono: self); pedidoDeBaixa?.abrir()
  }
  func baixarCapas(_ v: [(id: String, titulo: String, canal: String)]) {
    baixar(v.map { Baixa(id: $0.id, titulo: $0.titulo, canal: $0.canal, som: false, formato: "capa", pasta: Baixas.pastaPadrao) }, mostrar: v.count > 1)
  }
  func baixar(_ b: [Baixa], mostrar: Bool = true) {
    Baixas.unica.por(b)
    if mostrar, popoverBaixas?.isShown != true { mostrarBaixas(nil) }
  }
  func prepararBaixas() {
    baixasBotao.bezelStyle = .texturedRounded; baixasBotao.image = icone("baixar", tr("Downloads")); baixasBotao.target = self; baixasBotao.action = #selector(mostrarBaixas(_:))
    Baixas.unica.aoMudar = { [weak self] in self?.baixasMudaram() }
    Baixas.unica.aoTerminar = { [weak self] b in
      guard let self = self, self.popoverBaixas?.isShown != true else { return }
      self.avisoCurto(b.fase == .falhou ? tr("Um download falhou") : String(format: tr("Salvo em %@"), FileManager.default.displayName(atPath: b.pasta)))
    }
    baixasMudaram(); Baixas.unica.andar()
  }
  // the button only exists while there is something in the list
  func baixasMudaram() {
    let n = Baixas.unica.emCurso, tem = !Baixas.unica.itens.isEmpty
    baixasBotao.title = n == 0 ? "" : "\(n)"; baixasBotao.imagePosition = n == 0 ? .imageOnly : .imageLeading; baixasBotao.toolTip = tr("Downloads"); baixasBotao.sizeToFit()
    if let b = window?.toolbar {
      let onde = b.items.firstIndex { $0.itemIdentifier == .baixas }
      if tem, onde == nil { b.insertItem(withItemIdentifier: .baixas, at: (b.items.firstIndex { $0.itemIdentifier == .fila } ?? b.items.count - 1) + 1) }
      if !tem, let i = onde { popoverBaixas?.close(); b.removeItem(at: i) }
    }
    (popoverBaixas?.contentViewController as? ListaBaixas)?.recarregar()
  }
  @objc func mostrarBaixas(_ sender: Any?) {
    if let p = popoverBaixas, p.isShown { p.close(); return }
    let l = ListaBaixas(), p = NSPopover(); l.dono = self
    p.behavior = .transient; p.contentViewController = l; p.contentSize = NSSize(width: 380, height: 340); popoverBaixas = p
    l.recarregar()
    if Janela.testando { return }
    // the toolbar button may have been born just now: waits for it to have a place
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      if self.baixasBotao.window != nil { p.show(relativeTo: self.baixasBotao.bounds, of: self.baixasBotao, preferredEdge: .minY) }
      else if let v = self.window?.contentView { p.show(relativeTo: NSRect(x: v.bounds.width - 300, y: v.bounds.height - 60, width: 1, height: 1), of: v, preferredEdge: .minY) }
    }
  }
}
