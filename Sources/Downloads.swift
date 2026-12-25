// Downloads: the cover, the video or only the sound, with a list that shows what is on the way.
// The work is done by yt-dlp, a separate free program that is not part of Unfeed: the app looks for it on this Mac
// and, when it is missing, offers to install it. One download at a time; the list survives quitting the app.
import AppKit
import WebKit

struct Baixa: Codable, Equatable {
  enum Fase: String, Codable { case espera, baixando, juntando, pronta, falhou }
  var chave = UUID().uuidString
  var id: String, titulo: String, canal: String
  var som: Bool, formato: String   // video: height ("1080"); sound: "m4a" or "mp3"; cover: "capa"; transcript: "texto"
  var pasta: String
  var fase = Fase.espera, parte = 0.0, arquivo: String? = nil, motivo: String? = nil
  var caixa: String? = nil   // file type of a video: "mp4" (also when empty), "mov", "mkv" or "webm"; of a transcript: "txt", "tempo" or "srt"
  var lingua: String? = nil  // language of a transcript; empty is the one spoken
  func igual(_ b: Baixa) -> Bool { id == b.id && formato == b.formato && (caixa ?? "mp4") == (b.caixa ?? "mp4") && lingua == b.lingua && pasta == b.pasta }
  var altura: String { formato == "2160" ? "4K" : formato + "p" }
  var nomeDoFormato: String { formato == "capa" ? tr("Capa") : formato == "texto" ? tr("Transcrição") + " " + (caixa == "srt" ? "SRT" : "TXT") : som ? formato.uppercased() : altura + " " + (caixa ?? "mp4").uppercased() }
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
  // Homebrew works for minutes: closing the window does not stop it, and asking again joins the same installation
  private static var esperando: [() -> Void] = []
  static func instalar(_ brew: String, fim: @escaping () -> Void) {
    esperando.append(fim)
    guard esperando.count == 1 else { return }
    rodar(brew, ["install", "yt-dlp", "ffmpeg"]) { _, _, _ in let l = esperando; esperando = []; l.forEach { $0() } }
  }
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
    do { try p.run() } catch {
      saida.fileHandleForReading.readabilityHandler = nil; erro.fileHandleForReading.readabilityHandler = nil
      p.terminationHandler = nil; fila.async { acabou(0); acabou(1); grupo.leave() }
      DispatchQueue.main.async { fim(-1, "", error.localizedDescription) }; return nil
    }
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
    for n in novas where !itens.contains(where: { $0.igual(n) && [.espera, .baixando, .juntando].contains($0.fase) }) {
      itens.removeAll { $0.igual(n) }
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
  // The file is made in its own place and only then goes to the chosen folder. Made there, yt-dlp takes the MP4
  // of an earlier download as a piece of the new MOV, and deletes it.
  static func entregar(_ f: String, em pasta: String) throws -> String {
    let de = URL(fileURLWithPath: f), fm = FileManager.default, dir = URL(fileURLWithPath: pasta)
    let nome = de.deletingPathExtension().lastPathComponent, ext = de.pathExtension
    var alvo = dir.appendingPathComponent(de.lastPathComponent), n = 2
    while fm.fileExists(atPath: alvo.path) { alvo = dir.appendingPathComponent("\(nome) \(n).\(ext)"); n += 1 }
    try fm.moveItem(at: de, to: alvo)
    return alvo.path
  }
  static func argumentos(_ b: Baixa) -> [String] {
    var a = ["--ignore-config", "--no-playlist", "--no-warnings", "--newline", "--progress", "--no-simulate", "--no-mtime", "--embed-metadata",
             "--progress-template", "download:PARTE|%(progress._percent_str)s|%(info.vcodec)s", "--progress-template", "postprocess:JUNTANDO",
             "--print", "after_move:ARQUIVO|%(filepath)s", "-P", "home:" + obra(b.chave).appendingPathComponent("pronto").path, "-P", "temp:" + obra(b.chave).path]
    if b.som {
      a += ["-f", b.formato == "m4a" ? "ba[ext=m4a]/ba/b" : b.formato == "opus" ? "ba[acodec=opus]/ba/b" : "ba/b", "-x", "--audio-format", b.formato, "--audio-quality", "0", "-o", "%(title).150B.%(ext)s"]
    } else {
      let c = b.caixa ?? "mp4"
      switch c {
      // whatever YouTube has best
      case "mkv": a += ["-f", "bv*+ba/b", "-S", "res:\(b.formato)"]
      case "webm": a += ["-f", "bv*[ext=webm]+ba[ext=webm]/bv*[vcodec^=av01]+ba[ext=webm]", "-S", "res:\(b.formato)"]
      // Final Cut and iMovie only take H.264 and AAC, which YouTube has up to 1080p
      case "mov": a += ["-f", "bv*[vcodec^=avc1]+ba[acodec^=mp4a]/b[vcodec^=avc1]", "-S", "res:\(b.formato)"]
      // H.264 and AAC open in QuickTime and on the iPhone; above 1080p YouTube only has other formats
      default: a += ["-f", "bv*+ba/b", "-S", "res:\(b.formato),vcodec:h264,acodec:aac"]
      }
      a += ["--merge-output-format", c, "--remux-video", c, "-o", "%(title).150B (\(b.altura)).%(ext)s"]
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
    if b.formato == "texto" { baixarTexto(b, programa); return }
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
      let fechar = {
        try? FileManager.default.removeItem(at: Baixas.obra(b.chave))
        if let x = self.itens.first(where: { $0.chave == b.chave }) { self.aoTerminar?(x) }
        self.andar()
      }
      if self.itens.contains(where: { $0.chave == b.chave }) {
        var falha = erro
        if codigo == 0, let f = arquivo, FileManager.default.fileExists(atPath: f) {
          // another disk is a real copy, which takes a while: off the main thread
          self.atual = b.chave; self.trocar(b.chave, guardar: false) { $0.fase = .juntando; $0.parte = 1 }
          DispatchQueue.global(qos: .userInitiated).async {
            let r = Result { try Baixas.entregar(f, em: b.pasta) }
            DispatchQueue.main.async {
              self.atual = nil
              switch r {
              case .success(let onde): self.trocar(b.chave) { $0.fase = .pronta; $0.parte = 1; $0.arquivo = onde }
              case .failure(let e): NSLog("unfeed: could not deliver: \(e)")
                self.trocar(b.chave) { $0.fase = .falhou; $0.motivo = tr((e as? CocoaError)?.code == .fileWriteOutOfSpace ? "Sem espaço no disco." : "O Unfeed não pode gravar nessa pasta.") }
              }
              fechar()
            }
          }
          return
        }
        if codigo == 0 { falha = "no file" }
        NSLog("unfeed: download failed (\(codigo)): \(falha.suffix(600))")
        self.trocar(b.chave) { $0.fase = .falhou; $0.motivo = Baixas.explicar(falha) }
        fechar()
        return
      }
      // taken off the list while running: only now, with yt-dlp gone, do its pieces really leave the disk
      try? FileManager.default.removeItem(at: Baixas.obra(b.chave))
      self.andar()
    })
  }
  private func terminar(_ b: Baixa, _ f: String?, _ motivo: String?) {
    atual = nil; processo = nil
    trocar(b.chave) { $0.fase = f == nil ? .falhou : .pronta; $0.parte = 1; $0.arquivo = f; $0.motivo = motivo }
    if let x = itens.first(where: { $0.chave == b.chave }) { aoTerminar?(x) }
    andar()
  }
  // named after the video, never over another file; the same content twice stays as one
  static func gravar(_ d: Data, _ b: Baixa, _ ext: String) throws -> String {
    let limpo = String(b.titulo.map { "/:\\\n".contains($0) ? "-" : $0 }.prefix(120)).trimmingCharacters(in: CharacterSet(charactersIn: " ."))
    let base = limpo.isEmpty ? b.id : limpo, pasta = URL(fileURLWithPath: b.pasta)
    var alvo = pasta.appendingPathComponent(base + "." + ext), n = 2
    while FileManager.default.fileExists(atPath: alvo.path) {
      if (try? Data(contentsOf: alvo)) == d { return alvo.path }
      alvo = pasta.appendingPathComponent("\(base) \(n).\(ext)"); n += 1
    }
    try d.write(to: alvo, options: .atomic)
    return alvo.path
  }
  private func baixarTexto(_ b: Baixa, _ programa: String) {
    atual = b.chave; trocar(b.chave) { $0.fase = .baixando; $0.parte = 0.1 }
    processo = Ferramenta.rodar(programa, ["--ignore-config", "--no-playlist", "--no-warnings", "-O", Transcricao.pergunta, "--", "https://www.youtube.com/watch?v=" + b.id]) { [weak self] c, s, erro in
      guard let self = self else { return }
      guard c == 0, let d = (try? JSONSerialization.jsonObject(with: Data(s.utf8))) as? [String: Any] else { self.terminar(b, nil, Baixas.explicar(erro)); return }
      guard let u = Transcricao.escolher(d, b.lingua) else { self.terminar(b, nil, tr("Este vídeo não tem transcrição.")); return }
      self.trocar(b.chave, guardar: false) { $0.parte = 0.7 }
      URLSession.shared.dataTask(with: u) { d, r, _ in
        let l = d.map(Transcricao.falas) ?? [], codigo = (r as? HTTPURLResponse)?.statusCode ?? 0
        DispatchQueue.main.async {
          guard self.itens.contains(where: { $0.chave == b.chave }) else { self.atual = nil; self.processo = nil; self.andar(); return }   // cancelled
          guard codigo == 200, !l.isEmpty else { self.terminar(b, nil, tr(codigo == 0 ? "Sem conexão com o YouTube." : codigo == 200 ? "Este vídeo não tem transcrição." : "O YouTube pediu uma pausa. Tente mais tarde.")); return }
          let f = b.caixa ?? "txt", texto = Transcricao.montar(l, f, titulo: b.titulo, canal: b.canal, id: b.id)
          do { self.terminar(b, try Baixas.gravar(Data(texto.utf8), b, f == "srt" ? "srt" : "txt"), nil) } catch { self.terminar(b, nil, tr("O Unfeed não pode gravar nessa pasta.")) }
        }
      }.resume()
    }
  }
  // the largest cover YouTube has; small videos only have the smaller one
  private func baixarCapa(_ b: Baixa) {
    atual = b.chave; trocar(b.chave) { $0.fase = .baixando }
    var nomes = ["maxresdefault", "sddefault", "hqdefault"]
    func tentar() {
      guard !nomes.isEmpty, let u = URL(string: "https://i.ytimg.com/vi/\(b.id)/\(nomes.removeFirst()).jpg") else { acabar(nil, tr("Sem conexão com o YouTube.")); return }
      URLSession.shared.dataTask(with: u) { d, r, _ in
        DispatchQueue.main.async {
          guard self.itens.contains(where: { $0.chave == b.chave }) else { self.atual = nil; self.andar(); return }   // cancelled
          guard let d = d, (r as? HTTPURLResponse)?.statusCode == 200, NSImage(data: d) != nil else { tentar(); return }
          do { acabar(try Baixas.gravar(d, b, "jpg"), nil) } catch { acabar(nil, tr("O Unfeed não pode gravar nessa pasta.")) }
        }
      }.resume()
    }
    func acabar(_ f: String?, _ motivo: String?) { terminar(b, f, motivo) }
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
    janela.setContentSize(NSSize(width: Ajustes.largura, height: v.fittingSize.height))
  }
  let janela = NSPanel(contentRect: NSRect(x: 0, y: 0, width: Ajustes.largura, height: 300), styleMask: [.titled], backing: .buffered, defer: true)
  private let tipo = NSSegmentedControl(labels: [tr("Vídeo"), tr("Som"), tr("Transcrição")], trackingMode: .selectOne, target: nil, action: nil)
  private let lingua = NSPopUpButton(), qualidade = NSPopUpButton(), formato = NSPopUpButton(), recado = NSTextField(wrappingLabelWithString: "")
  private let pasta = NSButton(title: "", target: nil, action: nil), baixar = NSButton(title: tr("Baixar"), target: nil, action: nil)
  private let sair = NSButton(image: NSImage(systemSymbolName: "xmark", accessibilityDescription: tr("Fechar"))!, target: nil, action: nil)
  private let roda = NSProgressIndicator(), escolhas = NSStackView()
  private var linhaQualidade = NSView(), linhaFormato = NSView(), linhaTipo = NSView(), linhaLingua = NSView(), linhaPasta = NSView(), notaFormato: NSTextField?, cartaoDe: Int?
  private var caminho = Baixas.pastaPadrao, consulta: Process?
  private var linguas: [String] = [], linguaPedida: String?
  private var alturas: [Int]?, pesos: [String: Double] = [:]   // "1080 h264", "1080 vp9", "1080 melhor", "m4a", "opus"
  private static let todas = [("2160", "4K"), ("1440", "1440p"), ("1080", "1080p"), ("720", "720p"), ("480", "480p"), ("360", "360p")]
  private static let caixas = [("mp4", "Abre em qualquer aparelho."), ("mov", "Pra editar no Final Cut e no iMovie. Vai até 1080p."),
                               ("mkv", "A melhor imagem que o YouTube tem. Abre no IINA e no VLC."), ("webm", "Costuma ser menor. Abre no navegador e no VLC.")]
  private static let sons = [("m4a", "O som como está no YouTube."), ("mp3", "Abre em qualquer lugar."),
                             ("wav", "Sem compressão, pra editar. Ocupa bastante espaço."), ("opus", "Arquivo pequeno, som bom. Abre no IINA e no VLC.")]

  init(_ v: [(id: String, titulo: String, canal: String)], dono: Janela, texto: Bool = false) {
    videos = v; self.dono = dono; super.init(); montar()
    if texto { tipo.selectedSegment = 2; pintar() }
  }
  // same drawing as Settings and Notifications: title and X on top, rows in a card
  private func montar() {
    let u = UserDefaults.standard, dentro = Ajustes.largura - 2 * Ajustes.margem
    tipo.selectedSegment = u.bool(forKey: "baixarSom") ? 1 : 0
    for c in [tipo, lingua, qualidade, formato, pasta, baixar, sair] as [NSControl] { c.target = self }
    tipo.action = #selector(mudouTipo); lingua.action = #selector(mudouLingua); qualidade.action = #selector(mudouQualidade); formato.action = #selector(mudouFormato); pasta.action = #selector(escolherPasta); baixar.action = #selector(confirmar); sair.action = #selector(fechar)
    pasta.bezelStyle = .rounded; baixar.bezelStyle = .rounded; baixar.keyEquivalent = "\r"; baixar.bezelColor = .controlAccentColor
    sair.isBordered = false; sair.keyEquivalent = "\u{1b}"; sair.contentTintColor = .secondaryLabelColor; sair.toolTip = tr("Fechar")
    pasta.imagePosition = .imageLeading; pasta.alignment = .left; pasta.lineBreakMode = .byTruncatingMiddle
    for (c, l) in [(lingua, 210), (qualidade, 210), (formato, 210), (pasta, 210)] as [(NSView, CGFloat)] { c.widthAnchor.constraint(equalToConstant: l).isActive = true }
    let topo = NSTextField(labelWithString: videos.count == 1 ? tr("Baixar vídeo") : String(format: tr("Baixar %d vídeos"), videos.count))
    topo.font = .systemFont(ofSize: 15, weight: .bold)
    let vao = NSView(); vao.setContentHuggingPriority(.init(1), for: .horizontal)
    let cabeca = NSStackView(views: [topo, vao, sair])
    linhaTipo = Ajustes.linha("Tipo", nil, tipo); linhaQualidade = Ajustes.linha("Qualidade", nil, qualidade); linhaPasta = Ajustes.linha("Pasta", nil, pasta); linhaLingua = Ajustes.linha("Língua", nil, lingua)
    linhaFormato = Ajustes.linha("Formato", "Abre em qualquer aparelho.", formato)
    notaFormato = (linhaFormato.subviews.first { $0 is NSStackView } as? NSStackView)?.arrangedSubviews.last as? NSTextField
    notaFormato?.preferredMaxLayoutWidth = 230
    escolhas.orientation = .vertical; escolhas.spacing = 0
    recado.font = .systemFont(ofSize: 11); recado.textColor = .secondaryLabelColor; recado.isSelectable = false; recado.preferredMaxLayoutWidth = 320
    recado.setContentCompressionResistancePriority(.init(400), for: .horizontal)
    roda.style = .spinning; roda.controlSize = .small; roda.isDisplayedWhenStopped = false
    let vao2 = NSView(); vao2.setContentHuggingPriority(.init(1), for: .horizontal)
    let pe = NSStackView(views: [recado, vao2, roda, baixar]); pe.spacing = 10
    baixar.setContentCompressionResistancePriority(.required, for: .horizontal)
    let pilha = NSStackView(views: [cabeca, Ajustes.cartao([quais()]), escolhas, pe])
    pilha.orientation = .vertical; pilha.alignment = .leading; pilha.spacing = 14
    pilha.edgeInsets = NSEdgeInsets(top: 14, left: Ajustes.margem, bottom: 20, right: Ajustes.margem); pilha.translatesAutoresizingMaskIntoConstraints = false
    let v = NSView(); v.addSubview(pilha); janela.contentView = v
    NSLayoutConstraint.activate([pilha.topAnchor.constraint(equalTo: v.topAnchor), pilha.bottomAnchor.constraint(equalTo: v.bottomAnchor), pilha.leadingAnchor.constraint(equalTo: v.leadingAnchor), pilha.trailingAnchor.constraint(equalTo: v.trailingAnchor),
                                 v.widthAnchor.constraint(equalToConstant: Ajustes.largura), pe.widthAnchor.constraint(equalToConstant: dentro), cabeca.widthAnchor.constraint(equalToConstant: dentro + 8),
                                 sair.widthAnchor.constraint(equalToConstant: 32), sair.heightAnchor.constraint(equalToConstant: 32)])
    pintar()
  }
  // what is about to be downloaded: the cover and the title, or the first titles of the lot
  private func quais() -> NSView {
    let um = videos.count == 1, v = NSView()
    let nome = NSTextField(wrappingLabelWithString: um ? videos[0].titulo : videos.prefix(3).map { $0.titulo.count > 58 ? $0.titulo.prefix(57) + "…" : $0.titulo }.joined(separator: "\n"))
    nome.font = .systemFont(ofSize: 13, weight: um ? .medium : .regular); nome.isSelectable = false; nome.maximumNumberOfLines = um ? 2 : 3; nome.cell?.truncatesLastVisibleLine = true
    let sub = NSTextField(labelWithString: um ? videos[0].canal : videos.count > 3 ? String(format: tr("e mais %d"), videos.count - 3) : "")
    sub.font = .systemFont(ofSize: 11); sub.textColor = .secondaryLabelColor; sub.isHidden = sub.stringValue.isEmpty
    let textos = NSStackView(views: [nome, sub]); textos.orientation = .vertical; textos.alignment = .leading; textos.spacing = 3
    let capa = NSImageView(); capa.imageScaling = .scaleProportionallyUpOrDown; capa.wantsLayer = true; capa.layer?.cornerRadius = 6; capa.layer?.masksToBounds = true; capa.layer?.backgroundColor = NSColor.quaternaryLabelColor.cgColor
    capa.setAccessibilityElement(false)
    capa.isHidden = !um
    for x in [textos, capa] { x.translatesAutoresizingMaskIntoConstraints = false; v.addSubview(x) }
    let l: CGFloat = um ? 107 : 0
    nome.preferredMaxLayoutWidth = Ajustes.largura - 2 * Ajustes.margem - 2 * Ajustes.recuo - (um ? l + 12 : 0)
    NSLayoutConstraint.activate([capa.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: Ajustes.recuo), capa.centerYAnchor.constraint(equalTo: v.centerYAnchor), capa.widthAnchor.constraint(equalToConstant: l), capa.heightAnchor.constraint(equalToConstant: um ? 60 : 0),
                                 textos.leadingAnchor.constraint(equalTo: capa.trailingAnchor, constant: um ? 12 : 0), textos.trailingAnchor.constraint(lessThanOrEqualTo: v.trailingAnchor, constant: -Ajustes.recuo), textos.centerYAnchor.constraint(equalTo: v.centerYAnchor),
                                 textos.topAnchor.constraint(greaterThanOrEqualTo: v.topAnchor, constant: 12), v.heightAnchor.constraint(greaterThanOrEqualToConstant: um ? 84 : 42)])
    if um, let u = URL(string: "https://i.ytimg.com/vi/\(videos[0].id)/mqdefault.jpg") {
      URLSession.shared.dataTask(with: u) { [weak capa] d, _, _ in
        if let i = d.flatMap(NSImage.init(data:)) { DispatchQueue.main.async { capa?.image = i } }
      }.resume()
    }
    return v
  }
  private var som: Bool { tipo.selectedSegment == 1 }
  private var texto: Bool { tipo.selectedSegment == 2 }
  private func marcado(_ p: NSPopUpButton) -> String { p.selectedItem?.representedObject as? String ?? "" }
  private var chaveDoFormato: String { texto ? "baixarFormatoTexto" : som ? "baixarFormatoSom" : "baixarFormatoVideo" }
  static func nomeDaLingua(_ l: String) -> String {
    let n = Locale(identifier: idiomaAtual.rawValue).localizedString(forIdentifier: l) ?? l
    return n.prefix(1).uppercased() + n.dropFirst()
  }
  private func encher(_ p: NSPopUpButton, _ l: [(String, String)], _ i: Int) {
    p.removeAllItems()
    for (k, n) in l { p.addItem(withTitle: n); p.lastItem?.representedObject = k }
    p.selectItem(at: i)
  }
  private func pintar() {
    let u = UserDefaults.standard, falta = !Ferramenta.pronta, qual = tipo.selectedSegment
    if cartaoDe != qual {   // sound has no quality to choose: YouTube has one
      cartaoDe = qual
      escolhas.arrangedSubviews.forEach { $0.removeFromSuperview() }
      escolhas.addArrangedSubview(Ajustes.cartao(texto ? [linhaTipo, linhaLingua, linhaFormato, linhaPasta] : som ? [linhaTipo, linhaFormato, linhaPasta] : [linhaTipo, linhaQualidade, linhaFormato, linhaPasta]))
    }
    let tipos = texto ? Transcricao.formatos : som ? PedidoDeBaixa.sons : PedidoDeBaixa.caixas
    let querTipo = u.string(forKey: chaveDoFormato) ?? tipos[0].0
    let t = tipos.firstIndex { $0.0 == querTipo } ?? 0, caixa = tipos[t].0
    let mb = { (n: Double?) -> String in n.map { "  (" + ($0 >= 1000 ? String(format: "%.1f GB", $0 / 1000).replacingOccurrences(of: ".", with: tr(",")) : "\(Int(max(1, $0.rounded()))) MB") + ")" } ?? "" }
    encher(formato, tipos.map { ($0.0, texto ? Transcricao.nome($0.0) : ($0.0 == "webm" ? "WebM" : $0.0 == "opus" ? "Opus" : $0.0.uppercased()) + (som ? mb(pesos[$0.0]) : "")) }, t)
    let falada = [("", tr("A falada no vídeo"))] + linguas.map { ($0, PedidoDeBaixa.nomeDaLingua($0)) }
    encher(lingua, falada, falada.firstIndex { $0.0 == linguaPedida ?? "" } ?? 0)
    let familia = caixa == "mkv" ? "melhor" : caixa == "webm" ? "vp9" : "h264"
    let lista = PedidoDeBaixa.todas.filter { a in (caixa != "mov" || (Int(a.0) ?? 0) <= 1080) && (alturas.map { $0.contains { h in String(h) == a.0 } } ?? true) }
    let quer = Int(u.string(forKey: "baixarAltura") ?? "1080") ?? 1080
    // the chosen height may not exist in this video: takes the closest one below
    encher(qualidade, lista.map { ($0.0, $0.1 + mb(pesos[$0.0 + " " + familia])) }, lista.firstIndex { (Int($0.0) ?? 0) <= quer } ?? max(0, lista.count - 1))
    let alta = !som && !texto && caixa == "mp4" && (Int(marcado(qualidade)) ?? 0) > 1080
    notaFormato?.stringValue = tr(alta ? "Acima de 1080p, abre no IINA e no VLC. No QuickTime pode não abrir." : tipos[t].1)
    pasta.title = " " + FileManager.default.displayName(atPath: caminho); pasta.toolTip = caminho
    let img = NSWorkspace.shared.icon(forFile: caminho); img.size = NSSize(width: 16, height: 16); pasta.image = img
    for c in [tipo, lingua, qualidade, formato, pasta] as [NSControl] { c.isEnabled = !falta }
    if falta {
      let temBrew = Ferramenta.achar("brew") != nil
      recado.stringValue = tr("Pra baixar vídeos, o Unfeed usa o yt-dlp e o ffmpeg, dois programas gratuitos que não vêm com ele.") + " " + tr(temBrew ? "Instalo os dois pelo Homebrew, só desta vez." : "Copie o comando, cole no Terminal e volte aqui.")
      baixar.title = tr(temBrew ? "Instalar" : "Copiar comando")
    } else {
      baixar.title = tr("Baixar")
      recado.stringValue = tr("Baixe só o que você tem direito de guardar.")
    }
    acertarAltura()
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
    consulta = Ferramenta.rodar(p, ["--ignore-config", "--no-playlist", "--no-warnings", "-O", "%(formats.:.{height,width,vcodec,acodec,ext,filesize,filesize_approx,abr})j", "-O", Transcricao.pergunta, "--", "https://www.youtube.com/watch?v=" + videos[0].id]) { [weak self] c, s, _ in
      guard let self = self else { return }
      self.roda.stopAnimation(nil); self.consulta = nil
      let l = s.split(separator: "\n").map { try? JSONSerialization.jsonObject(with: Data($0.utf8)) }
      guard c == 0, let f = l.first as? [[String: Any]] else { return }
      if l.count > 1, let d = l[1] as? [String: Any] { self.linguas = Transcricao.faixas(d).map { $0.lingua } }
      self.lerFormatos(f)
    }
  }
  func lerFormatos(_ f: [[String: Any]]) {
    let n = { (x: Any?) -> Double in (x as? NSNumber)?.doubleValue ?? 0 }, peso = { (x: [String: Any]) -> Double in let a = n(x["filesize"]); return (a > 0 ? a : n(x["filesize_approx"])) / 1_000_000 }
    let imagens = f.filter { ($0["vcodec"] as? String ?? "none") != "none" && n($0["height"]) > 0 }
    let sons = f.filter { ($0["vcodec"] as? String ?? "none") == "none" && ($0["acodec"] as? String ?? "none") != "none" }
    // vertical video: "1080p" is the short side
    let lado = { (x: [String: Any]) -> Int in Int(min(n(x["height"]), n(x["width"]) > 0 ? n(x["width"]) : n(x["height"]))) }
    guard !imagens.isEmpty else { pintar(); return }
    let somDe = { (e: String) -> Double in sons.filter { ($0["ext"] as? String) == e }.map(peso).max() ?? sons.map(peso).max() ?? 0 }
    let m4a = somDe("m4a"), opus = somDe("webm")
    let codec = { (x: [String: Any], c: String) -> Bool in (x["vcodec"] as? String ?? "").hasPrefix(c) }
    var achadas: [Int] = []
    for (k, _) in PedidoDeBaixa.todas {
      let h = Int(k)!, destas = imagens.filter { abs(lado($0) - h) <= h / 12 }
      guard !destas.isEmpty else { continue }
      achadas.append(h)
      let avc = destas.filter { codec($0, "avc1") }, vp9 = destas.filter { ($0["ext"] as? String) == "webm" }, av1 = destas.filter { codec($0, "av01") }
      for (nome, quais, audio) in [("h264", avc, m4a), ("vp9", vp9, opus), ("melhor", av1.isEmpty ? vp9 : av1, opus)] {
        let p = (quais.isEmpty ? destas : quais).map(peso).max() ?? 0
        if p > 0 { pesos[k + " " + nome] = p + audio }
      }
    }
    if m4a > 0 { pesos["m4a"] = m4a }
    if opus > 0 { pesos["opus"] = opus }
    if !achadas.isEmpty { alturas = achadas }
    pintar()
  }
  // the window opens on video or sound, whichever was last; transcripts have their own item in the menus
  @objc private func mudouTipo() { if !texto { UserDefaults.standard.set(som, forKey: "baixarSom") }; pintar() }
  @objc private func mudouLingua() { linguaPedida = marcado(lingua).isEmpty ? nil : marcado(lingua) }
  @objc private func mudouQualidade() {
    UserDefaults.standard.set(marcado(qualidade), forKey: "baixarAltura"); pintar()
  }
  @objc private func mudouFormato() { UserDefaults.standard.set(marcado(formato), forKey: chaveDoFormato); pintar() }
  @objc private func escolherPasta() {
    let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = false; p.canCreateDirectories = true; p.directoryURL = URL(fileURLWithPath: caminho); p.prompt = tr("Escolher")
    p.beginSheetModal(for: janela) { [weak self] r in if r == .OK, let u = p.url { self?.mudarPasta(u.path) } }
  }
  func mudarPasta(_ c: String) { caminho = c; UserDefaults.standard.set(c, forKey: "pastaBaixar"); pintar() }
  @objc func confirmar() {
    if !Ferramenta.pronta { instalar(); return }
    let s = som, c = caminho, tipo = marcado(formato), qual = texto ? "texto" : s ? tipo : marcado(qualidade), l = texto ? linguaPedida : nil
    fechar()
    dono?.baixar(videos.map { Baixa(id: $0.id, titulo: $0.titulo, canal: $0.canal, som: s, formato: qual, pasta: c, caixa: s ? nil : tipo, lingua: l) })
  }
  private func instalar() {
    let comando = "brew install yt-dlp ffmpeg"
    guard let brew = Ferramenta.achar("brew") else { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(comando, forType: .string); defer { acertarAltura() }; recado.stringValue = tr("Copiado. Cole no Terminal e, quando terminar, abra esta janela de novo.") + "\n" + comando; return }
    baixar.isEnabled = false; roda.startAnimation(nil); recado.stringValue = tr("Instalando. Leva alguns minutos."); acertarAltura()
    Ferramenta.instalar(brew) { [weak self] in
      guard let self = self else { return }
      self.baixar.isEnabled = true; self.roda.stopAnimation(nil); self.pintar()
      if Ferramenta.pronta { self.buscarTamanhos() } else { self.recado.stringValue = tr("Não consegui instalar. No Terminal, rode:") + " " + comando; self.acertarAltura() }
    }
  }
  @objc func fechar() {
    consulta?.interrupt(); consulta = nil
    janela.sheetParent?.endSheet(janela); janela.orderOut(nil); dono?.pedidoDeBaixa = nil
  }
  // test mode: chooses without a mouse
  func escolherTexto(_ k: String) {   // "srt" or "txt pt-BR"
    let q = k.split(separator: " ").map(String.init)
    tipo.selectedSegment = 2; UserDefaults.standard.set(q[0], forKey: chaveDoFormato); linguaPedida = q.count > 1 ? q[1] : nil; pintar()
  }
  func escolher(_ s: Bool, _ k: String) {   // "mp3", "720" or "720 mkv"
    let u = UserDefaults.standard, q = k.split(separator: " ").map(String.init)
    tipo.selectedSegment = s ? 1 : 0; u.set(s, forKey: "baixarSom")
    if s { u.set(q[0], forKey: "baixarFormatoSom") } else { u.set(q[0], forKey: "baixarAltura"); if q.count > 1 { u.set(q[1], forKey: "baixarFormatoVideo") } }
    pintar()
  }
  var resumo: String { "\(texto ? "texto [\(lingua.itemTitles.joined(separator: " | "))]" : som ? "som" : "video") [\(qualidade.itemTitles.joined(separator: " | "))] = \(qualidade.titleOfSelectedItem ?? "-") formato [\(formato.itemTitles.joined(separator: " | "))] = \(formato.titleOfSelectedItem ?? "-") pasta=\(caminho) botao=\(baixar.title) recado=\(recado.stringValue)" }
}

// covers of the queue and of the downloads: the oldest leave when there are too many, or when the Mac needs memory
enum Capas {
  static let prontas: NSCache<NSString, NSImage> = { let c = NSCache<NSString, NSImage>(); c.countLimit = 200; return c }()
}

// ---------- the list of downloads (popover on the toolbar button) ----------
final class ListaBaixas: NSViewController, NSTableViewDataSource, NSTableViewDelegate {
  weak var dono: Janela?
  let tabela = NSTableView(), titulo = NSTextField(labelWithString: ""), limpar = NSButton(title: tr("Limpar"), target: nil, action: nil)
  private var chaves: [String] = []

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
    if let i = Capas.prontas.object(forKey: b.id as NSString) { l.capa.image = i } else if let u = URL(string: "https://i.ytimg.com/vi/\(b.id)/mqdefault.jpg") {
      URLSession.shared.dataTask(with: u) { [weak l] d, _, _ in
        guard let i = d.flatMap(NSImage.init(data:)) else { return }
        DispatchQueue.main.async { Capas.prontas.setObject(i, forKey: b.id as NSString); l?.capa.image = i }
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
  func pedirBaixa(_ v: [(id: String, titulo: String, canal: String)], texto: Bool = false) {
    guard !v.isEmpty, pedidoDeBaixa == nil else { return }
    pedidoDeBaixa = PedidoDeBaixa(v, dono: self, texto: texto); pedidoDeBaixa?.abrir()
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
    if popoverBaixas?.isShown == true || Janela.testando { (popoverBaixas?.contentViewController as? ListaBaixas)?.recarregar() }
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
