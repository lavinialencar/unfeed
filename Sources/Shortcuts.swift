// Keyboard shortcuts: the list of actions, the key for each, and the window to change them.
import AppKit

struct Tecla: Equatable {
  var tecla: String, mods: NSEvent.ModifierFlags
  // keys without a letter: saved name → (character the menu understands, drawing)
  static let especiais: [String: (String, String)] = {
    var d: [String: (String, String)] = ["left": ("\u{F702}", "←"), "right": ("\u{F703}", "→"), "up": ("\u{F700}", "↑"), "down": ("\u{F701}", "↓"), "space": (" ", tr("Espaço")), "return": ("\r", "↩")]
    for n in 1...19 { d["f\(n)"] = (String(UnicodeScalar(UInt32(0xF703 + n))!), "F\(n)") }
    return d
  }()
  private static let codigos: [UInt16: String] = [123: "left", 124: "right", 125: "down", 126: "up", 49: "space", 36: "return", 122: "f1", 120: "f2", 99: "f3", 118: "f4", 96: "f5", 97: "f6", 98: "f7", 100: "f8", 101: "f9", 109: "f10", 103: "f11", 111: "f12"]
  private static let nomes: [(NSEvent.ModifierFlags, String, String)] = [(.control, "ctrl", "⌃"), (.option, "alt", "⌥"), (.shift, "shift", "⇧"), (.command, "cmd", "⌘")]
  init(_ tecla: String, _ mods: NSEvent.ModifierFlags) { self.tecla = tecla; self.mods = mods.intersection([.control, .option, .shift, .command]) }
  init?(texto: String) {
    var p = texto.components(separatedBy: "+"); guard let t = p.popLast(), !p.contains(where: { x in !Tecla.nomes.contains { $0.1 == x } }) else { return nil }
    let k = t == "mais" ? "+" : t; guard k.count == 1 || Tecla.especiais[k] != nil else { return nil }
    self.init(k, NSEvent.ModifierFlags(Tecla.nomes.filter { p.contains($0.1) }.map { $0.0 }))
  }
  init?(_ e: NSEvent) {
    if let n = Tecla.codigos[e.keyCode] { self.init(n, e.modifierFlags); return }
    guard let c = e.characters(byApplyingModifiers: []), !c.isEmpty else { return nil }
    self.init(c.lowercased(), e.modifierFlags)
    guard tecla.count == 1, tecla.unicodeScalars.allSatisfy({ $0.value > 32 && $0.value < 0xF700 }) else { return nil }
  }
  var texto: String { (Tecla.nomes.filter { mods.contains($0.0) }.map { $0.1 } + [tecla == "+" ? "mais" : tecla]).joined(separator: "+") }
  var desenho: String { Tecla.nomes.filter { mods.contains($0.0) }.map { $0.2 }.joined() + (Tecla.especiais[tecla]?.1 ?? tecla.uppercased()) }
  var paraMenu: String { Tecla.especiais[tecla]?.0 ?? tecla }
  var eFuncao: Bool { tecla.count > 1 && tecla.hasPrefix("f") }
}

enum Teclado {
  struct Acao { let id: String, nome: String, padrao: String, seletor: Selector, tag: Int }
  static let video = [
    Acao(id: "tocar", nome: "Tocar ou pausar", padrao: "shift+cmd+k", seletor: #selector(Janela.teclaTocar), tag: 0),
    Acao(id: "proximo", nome: "Próximo vídeo", padrao: "shift+cmd+n", seletor: #selector(Janela.teclaProximo), tag: 0),
    Acao(id: "anterior", nome: "Vídeo anterior", padrao: "shift+cmd+b", seletor: #selector(Janela.teclaAnterior), tag: 0),
    Acao(id: "capProximo", nome: "Próximo capítulo", padrao: "alt+cmd+right", seletor: #selector(Janela.teclaCapProximo), tag: 0),
    Acao(id: "capAnterior", nome: "Capítulo anterior", padrao: "alt+cmd+left", seletor: #selector(Janela.teclaCapAnterior), tag: 0),
    Acao(id: "fila", nome: "Abrir a fila", padrao: "shift+cmd+l", seletor: #selector(Janela.mostrarFila(_:)), tag: 0),
    Acao(id: "mini", nome: "Miniplayer", padrao: "shift+cmd+m", seletor: #selector(Janela.teclaMini), tag: 0),
    Acao(id: "pip", nome: "Vídeo flutuante", padrao: "shift+cmd+p", seletor: #selector(Janela.alternarPiP), tag: 0),
    Acao(id: "fechar", nome: "Fechar o vídeo", padrao: "shift+cmd+w", seletor: #selector(Janela.teclaFechar), tag: 0),
  ]
  static let navegar = [
    Acao(id: "buscar", nome: "Buscar no YouTube", padrao: "cmd+f", seletor: #selector(Janela.focarBusca), tag: 0),
    Acao(id: "voltar", nome: "Voltar", padrao: "cmd+[", seletor: #selector(Janela.voltar), tag: 0),
    Acao(id: "avancar", nome: "Avançar", padrao: "cmd+]", seletor: #selector(Janela.avancar), tag: 0),
    Acao(id: "recarregar", nome: "Recarregar", padrao: "cmd+r", seletor: #selector(Janela.recarregar), tag: 0),
    Acao(id: "aumentar", nome: "Aumentar", padrao: "cmd+mais", seletor: #selector(Janela.aumentarZoom), tag: 0),
    Acao(id: "diminuir", nome: "Diminuir", padrao: "cmd+-", seletor: #selector(Janela.diminuirZoom), tag: 0),
    Acao(id: "tamanho", nome: "Tamanho Real", padrao: "cmd+0", seletor: #selector(Janela.zoomNormal), tag: 0),
    Acao(id: "cheia", nome: "Tela Cheia", padrao: "ctrl+cmd+f", seletor: #selector(NSWindow.toggleFullScreen(_:)), tag: 0),
  ]
  static let abas = SECOES.enumerated().map { i, s in Acao(id: "aba\(i + 1)", nome: s.nome, padrao: "cmd+\(i + 1)", seletor: #selector(Janela.irParaSecao(_:)), tag: i) }
  static var todas: [Acao] { video + navegar + abas }
  // only what the user changed is saved: id → "cmd+shift+n", or empty for no shortcut
  static var mudados: [String: String] {
    get { UserDefaults.standard.dictionary(forKey: "atalhos") as? [String: String] ?? [:] }
    set { if newValue.isEmpty { UserDefaults.standard.removeObject(forKey: "atalhos") } else { UserDefaults.standard.set(newValue, forKey: "atalhos") } }
  }
  static func tecla(_ a: Acao) -> Tecla? { let m = mudados[a.id]; return m == "" ? nil : m.flatMap(Tecla.init(texto:)) ?? Tecla(texto: a.padrao) }
  static let doMac = Set(["cmd+q", "cmd+h", "alt+cmd+h", "cmd+m", "cmd+w", "cmd+z", "shift+cmd+z", "cmd+x", "cmd+c", "cmd+v", "cmd+a", "cmd+,", "cmd+space", "ctrl+space", "alt+cmd+space", "shift+cmd+3", "shift+cmd+4", "shift+cmd+5"])
  // returns the reason when it fails
  static func mudar(_ id: String, _ t: Tecla?) -> String? {
    guard let a = todas.first(where: { $0.id == id }) else { return "?" }
    var m = mudados
    if let t = t {
      guard t.eFuncao || t.mods.contains(.command) || t.mods.contains(.control) else { return tr("Use ⌘ ou ⌃ junto com a tecla.") }
      if doMac.contains(t.texto) { return String(format: tr("%@ já é do Mac."), t.desenho) }
      if let dono = todas.first(where: { $0.id != id && tecla($0) == t }) { return String(format: tr("%@ já é de: %@."), t.desenho, tr(dono.nome)) }
      m[id] = t.texto == a.padrao ? nil : t.texto
    } else { m[id] = "" }
    mudados = m; return nil
  }
  static func item(_ a: Acao) -> NSMenuItem {
    let t = tecla(a), i = NSMenuItem(title: tr(a.nome), action: a.seletor, keyEquivalent: t?.paraMenu ?? "")
    i.keyEquivalentModifierMask = t?.mods ?? []; i.tag = a.tag
    i.allowsAutomaticKeyEquivalentLocalization = false
    return i
  }
  // second key of an action, only while the main one is the default and no one else uses it
  static func apelido(_ id: String, _ texto: String) -> [NSMenuItem] {
    guard mudados[id] == nil, let a = todas.first(where: { $0.id == id }), let t = Tecla(texto: texto), !todas.contains(where: { tecla($0) == t }) else { return [] }
    let i = item(a); i.keyEquivalent = t.paraMenu; i.keyEquivalentModifierMask = t.mods; i.isHidden = true; i.allowsKeyEquivalentWhenHidden = true
    return [i]
  }
  // Guide lines, with the active keys
  static var guia: [(String, String)] {
    let abasIguais = !abas.contains { mudados[$0.id] != nil }
    return (abasIguais ? [("⌘1 a ⌘7", "Abre as abas, na ordem da barra.")] : abas.compactMap { a in tecla(a).map { ($0.desenho, a.nome) } })
      + (navegar + video).compactMap { a in tecla(a).map { ($0.desenho, a.nome) } } + [(tr("Ajustes"), "Em Atalhos de teclado dá pra trocar cada um.")]
  }
}

extension Janela {
  @objc func teclaTocar() { tocarOuPausar() }
  @objc func teclaProximo() { proximoVideo() }
  @objc func teclaAnterior() { videoAnterior() }
  @objc func teclaCapProximo() { player?.evaluateJavaScript("window.telaTrocarCapitulo && window.telaTrocarCapitulo(1)") }
  @objc func teclaCapAnterior() { player?.evaluateJavaScript("window.telaTrocarCapitulo && window.telaTrocarCapitulo(-1)") }
  @objc func teclaFechar() { if player != nil { fecharPlayer() } }
  @objc func teclaMini() { guard player != nil else { return }; if playerCheio { encolherPlayer() } else { abrirPlayerGrande() } }
  func atalhosMudaram() {
    (NSApp.delegate as? Delegado)?.montarMenu()
    guiaJanela?.close(); guiaJanela = nil
  }
  @objc func abrirAtalhos() {
    if atalhosJanela == nil { atalhosJanela = JanelaDeAtalhos(dono: self) } else { atalhosJanela?.montar() }
    if Janela.testando { return }
    if atalhosJanela?.window?.isVisible != true { atalhosJanela?.window?.center() }
    atalhosJanela?.showWindow(nil); atalhosJanela?.window?.makeKeyAndOrderFront(nil)
  }
}

// button that shows the key; clicked, waits for the new one. Esc cancels, Delete removes.
final class BotaoDeTecla: NSButton {
  var acao: Teclado.Acao!, aoMudar: ((String?) -> Void)?
  private var olho: Any?
  static weak var ouvindo: BotaoDeTecla?
  convenience init(_ a: Teclado.Acao, _ aoMudar: @escaping (String?) -> Void) {
    self.init(title: "", target: nil, action: nil)
    acao = a; self.aoMudar = aoMudar; bezelStyle = .rounded; target = self; action = #selector(ouvir)
    widthAnchor.constraint(equalToConstant: 120).isActive = true
    setAccessibilityLabel(tr(a.nome)); mostrar()
  }
  func mostrar() { title = Teclado.tecla(acao)?.desenho ?? tr("Nenhum") }
  @objc func ouvir() {
    if olho != nil { parar(); return }
    BotaoDeTecla.ouvindo?.parar(); BotaoDeTecla.ouvindo = self
    title = tr("Digite…")
    olho = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown]) { [weak self] e in
      guard let self = self else { return e }
      if e.type == .leftMouseDown { if !(e.window === self.window && self.bounds.contains(self.convert(e.locationInWindow, from: nil))) { self.parar() }; return e }
      guard e.window === self.window else { self.parar(); return e }
      self.recebeu(e); return nil
    }
  }
  func parar() { if let o = olho { NSEvent.removeMonitor(o) }; olho = nil; mostrar() }
  override func viewWillMove(toWindow w: NSWindow?) { super.viewWillMove(toWindow: w); if w == nil { parar() } }
  func recebeu(_ e: NSEvent) {
    let puras = e.modifierFlags.intersection([.command, .control, .option, .shift]).isEmpty
    if e.keyCode == 53, puras { parar(); return }
    var erro: String?
    if [51, 117].contains(e.keyCode), puras { erro = Teclado.mudar(acao.id, nil) }
    else if let t = Tecla(e) { erro = Teclado.mudar(acao.id, t) } else { return }
    parar(); aoMudar?(erro)
  }
}

final class JanelaDeAtalhos: NSWindowController {
  weak var dono: Janela?
  private(set) var recado = NSTextField(wrappingLabelWithString: "")
  private var botoes: [BotaoDeTecla] = []
  static let largura: CGFloat = 460
  convenience init(dono: Janela) {
    let w = NSPanel(contentRect: NSRect(x: 0, y: 0, width: JanelaDeAtalhos.largura, height: 560), styleMask: [.titled, .closable], backing: .buffered, defer: false)
    w.isReleasedWhenClosed = false
    self.init(window: w); self.dono = dono; montar()
  }
  func montar() {
    guard let w = window else { return }
    w.title = tr("Atalhos de teclado")
    let margem = Ajustes.margem, dentro = JanelaDeAtalhos.largura - 2 * margem, pilha = NSStackView()
    pilha.orientation = .vertical; pilha.alignment = .leading; pilha.spacing = 8
    pilha.edgeInsets = NSEdgeInsets(top: 20, left: margem, bottom: 24, right: margem)
    recado = NSTextField(wrappingLabelWithString: ""); recado.font = .systemFont(ofSize: 12); recado.isSelectable = false
    recado.preferredMaxLayoutWidth = dentro
    avisar(nil); pilha.addArrangedSubview(recado)
    botoes = []
    for (titulo, acoes) in [("Vídeo", Teclado.video), ("Navegar", Teclado.navegar), ("Abas", Teclado.abas)] {
      if let u = pilha.arrangedSubviews.last { pilha.setCustomSpacing(20, after: u) }
      let t = NSTextField(labelWithString: tr(titulo)); t.font = .systemFont(ofSize: 13, weight: .semibold); pilha.addArrangedSubview(t)
      let cartao = NSBox(); cartao.boxType = .custom; cartao.titlePosition = .noTitle; cartao.cornerRadius = 10; cartao.borderWidth = 0; cartao.contentViewMargins = .zero
      cartao.fillColor = NSColor(name: nil) { $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? NSColor(white: 1, alpha: 0.06) : NSColor(white: 0, alpha: 0.045) }
      let corpo = NSStackView(); corpo.orientation = .vertical; corpo.alignment = .leading; corpo.spacing = 8
      corpo.edgeInsets = NSEdgeInsets(top: 10, left: Ajustes.recuo, bottom: 10, right: Ajustes.recuo)
      for a in acoes {
        let nome = NSTextField(labelWithString: tr(a.nome)); nome.font = .systemFont(ofSize: 13)
        let b = BotaoDeTecla(a) { [weak self] erro in
          self?.avisar(erro); self?.botoes.forEach { $0.mostrar() }
          if erro == nil { self?.dono?.atalhosMudaram() }
        }
        botoes.append(b)
        let l = NSStackView(views: [nome, NSView(), b]); l.orientation = .horizontal
        corpo.addArrangedSubview(l); l.widthAnchor.constraint(equalToConstant: dentro - 2 * Ajustes.recuo).isActive = true
      }
      corpo.translatesAutoresizingMaskIntoConstraints = false
      if let c = cartao.contentView {
        c.addSubview(corpo)
        NSLayoutConstraint.activate([corpo.topAnchor.constraint(equalTo: c.topAnchor), corpo.bottomAnchor.constraint(equalTo: c.bottomAnchor), corpo.leadingAnchor.constraint(equalTo: c.leadingAnchor), corpo.trailingAnchor.constraint(equalTo: c.trailingAnchor)])
      }
      pilha.addArrangedSubview(cartao); cartao.widthAnchor.constraint(equalToConstant: dentro).isActive = true
    }
    if let u = pilha.arrangedSubviews.last { pilha.setCustomSpacing(20, after: u) }
    let volta = BotaoComAcao(title: tr("Voltar ao padrão"), target: nil, action: nil); volta.bezelStyle = .rounded; volta.target = volta; volta.action = #selector(BotaoComAcao.clicou)
    volta.aoClicar = { [weak self] in Teclado.mudados = [:]; self?.botoes.forEach { $0.parar() }; self?.avisar(nil); self?.dono?.atalhosMudaram() }
    pilha.addArrangedSubview(volta)
    let fundo = Guia.FundoVirado(), rolagem = NSScrollView(); rolagem.hasVerticalScroller = true; rolagem.drawsBackground = false
    for v in [pilha, fundo] as [NSView] { v.translatesAutoresizingMaskIntoConstraints = false }
    fundo.addSubview(pilha); rolagem.documentView = fundo; w.contentView = rolagem
    NSLayoutConstraint.activate([
      fundo.topAnchor.constraint(equalTo: rolagem.contentView.topAnchor), fundo.leadingAnchor.constraint(equalTo: rolagem.contentView.leadingAnchor), fundo.widthAnchor.constraint(equalToConstant: JanelaDeAtalhos.largura),
      pilha.topAnchor.constraint(equalTo: fundo.topAnchor), pilha.bottomAnchor.constraint(equalTo: fundo.bottomAnchor), pilha.leadingAnchor.constraint(equalTo: fundo.leadingAnchor), pilha.widthAnchor.constraint(equalToConstant: JanelaDeAtalhos.largura),
    ])
    fundo.layoutSubtreeIfNeeded()
    w.setContentSize(NSSize(width: JanelaDeAtalhos.largura, height: min(pilha.fittingSize.height, ((dono?.window?.screen ?? NSScreen.main)?.visibleFrame.height ?? 800) - 80)))
  }
  func avisar(_ erro: String?) {
    recado.stringValue = erro ?? tr("Clique num atalho e aperte a tecla nova. Esc desiste, Delete tira.")
    recado.textColor = erro == nil ? .secondaryLabelColor : .labelColor
  }
}
