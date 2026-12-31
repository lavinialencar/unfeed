// The player and everything around it:
// 1. Single player: the video plays on its own dedicated page. When switching tabs or going home, it shrinks
//    to the corner (mini) and keeps playing. Only closes via the X button.
// 2. Fixed queue, Spotify style: a single list for the entire app, saved on the Mac (persists across app restarts).
//    Cover buttons and the three-dot menu add to it; when a video ends, the next one in the queue plays.
// 3. External video: enables Portuguese dubbing, and if unavailable, Portuguese subtitles (translated if needed).
// 4. Picture in Picture: the video floats above other apps (toolbar button and, if enabled, on app exit).
import AppKit
import WebKit

// ---------- queue ----------
struct ItemFila: Codable, Equatable {
  var id: String
  var titulo: String
  var canal: String
}

enum Fila {
  static func carregar() -> [ItemFila] {
    guard let d = UserDefaults.standard.data(forKey: "fila"),
          let f = try? JSONDecoder().decode([ItemFila].self, from: d) else { return [] }
    return f
  }
  static func salvar(_ f: [ItemFila]) {
    if let d = try? JSONEncoder().encode(f) { UserDefaults.standard.set(d, forKey: "fila") }
  }
}

func idDoVideo(_ u: URL?) -> String? {
  guard let u = u, u.path == "/watch",
        let v = URLComponents(url: u, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "v" })?.value,
        idDeVideoValido(v) else { return nil }
  return v
}

func idDeVideoValido(_ id: String) -> Bool {
  id.count == 11 && id.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }
}

// ---------- mini player frame: shadow, rounded corners, and overlay buttons ----------
final class BotaoMini: NSButton {
  override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
}

final class MolduraMini: NSView {
  var aoClicar: (() -> Void)?
  var aoFechar: (() -> Void)?
  var aoTocarPausar: (() -> Void)?
  var aoClicarDireito: (() -> Void)?
  var aoClicarDuplo: (() -> Void)?
  var aoClicarDuploDireito: (() -> Void)?
  // the menu waits a moment: if a second click follows, it is a double click and becomes a floating video (same as the full video)
  private var esperaMenu: DispatchWorkItem?
  override func rightMouseDown(with e: NSEvent) {
    if let m = esperaMenu { m.cancel(); esperaMenu = nil; aoClicarDuploDireito?(); return }
    let m = DispatchWorkItem { [weak self] in self?.esperaMenu = nil; self?.aoClicarDireito?() }
    esperaMenu = m
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.28, execute: m)
  }
  // the first click immediately expands the video without waiting. A second click would normally hit the page and pause: here it is
  // intercepted beforehand and toggles full screen
  private var olheiro: Any?
  private func esperarSegundoClique() {
    pararDeEsperar()
    let onde = NSEvent.mouseLocation, duplo = aoClicarDuplo
    var pegou = false
    let olho = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .leftMouseUp]) { [weak self] e in
      if e.type == .leftMouseUp {
        guard pegou else { return e }
        self?.pararDeEsperar(); return nil
      }
      let agora = NSEvent.mouseLocation
      guard e.clickCount == 2, abs(agora.x - onde.x) + abs(agora.y - onde.y) < 8 else { self?.pararDeEsperar(); return e }
      pegou = true; duplo?(); return nil
    }
    olheiro = olho
    DispatchQueue.main.asyncAfter(deadline: .now() + NSEvent.doubleClickInterval + 0.05) { [weak self] in if !pegou { self?.pararDeEsperar() } }
  }
  deinit { if let o = olheiro { NSEvent.removeMonitor(o) } }
  private func pararDeEsperar() { if let o = olheiro { NSEvent.removeMonitor(o) }; olheiro = nil }
  let cobertura = NSView()
  let fechar = BotaoMini()
  let tocar = BotaoMini()
  let aumentar = BotaoMini()
  var arrastou = false
  var inicioArraste: NSPoint = .zero
  var origemInicio: NSPoint = .zero

  override init(frame: NSRect) {
    super.init(frame: frame)
    wantsLayer = true
    layer?.shadowColor = NSColor.black.cgColor
    layer?.shadowOpacity = 0.45
    layer?.shadowRadius = 18
    layer?.shadowOffset = CGSize(width: 0, height: -6)
    cobertura.wantsLayer = true
    for (b, simbolo, dica) in [(fechar, "xmark", tr("Fechar o vídeo")), (tocar, "pause.fill", tr("Tocar ou pausar")),
                               (aumentar, "arrow.up.left.and.arrow.down.right", tr("Voltar pro vídeo grande"))] {
      b.bezelStyle = .regularSquare
      b.isBordered = false
      b.image = NSImage(systemSymbolName: simbolo, accessibilityDescription: dica)
      b.toolTip = dica
      b.contentTintColor = .white
      b.wantsLayer = true
      b.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.55).cgColor
      b.layer?.cornerRadius = 15
      b.target = self
      b.alphaValue = 0
    }
    fechar.action = #selector(clicouFechar)
    tocar.action = #selector(clicouTocar)
    aumentar.action = #selector(clicouAumentar)
  }
  required init?(coder: NSCoder) { fatalError() }

  // the page slides in beneath the overlay (which captures clicks) and buttons
  func encaixar(_ pagina: NSView) {
    pagina.removeFromSuperview()
    pagina.frame = bounds
    pagina.autoresizingMask = [.width, .height]
    pagina.wantsLayer = true
    pagina.layer?.cornerRadius = 12
    pagina.layer?.masksToBounds = true
    addSubview(pagina)
    cobertura.frame = bounds
    cobertura.autoresizingMask = [.width, .height]
    addSubview(cobertura)
    for b in [fechar, tocar, aumentar] { addSubview(b) }
    posicionarBotoes()
  }
  override func resizeSubviews(withOldSize s: NSSize) { super.resizeSubviews(withOldSize: s); posicionarBotoes() }
  func posicionarBotoes() {
    let l: CGFloat = 30, m: CGFloat = 8
    fechar.frame = NSRect(x: m, y: bounds.height - l - m, width: l, height: l)
    aumentar.frame = NSRect(x: bounds.width - l - m, y: bounds.height - l - m, width: l, height: l)
    tocar.frame = NSRect(x: (bounds.width - 44) / 2, y: (bounds.height - 44) / 2, width: 44, height: 44)
    tocar.layer?.cornerRadius = 22
  }
  func mostrarTocando(_ tocando: Bool) {
    tocar.image = NSImage(systemSymbolName: tocando ? "pause.fill" : "play.fill", accessibilityDescription: tr("Tocar ou pausar"))
  }
  override func updateTrackingAreas() {
    trackingAreas.forEach(removeTrackingArea)
    addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
  }
  override func mouseEntered(with e: NSEvent) { botoes(ver: true) }
  override func mouseExited(with e: NSEvent) { botoes(ver: false) }
  func botoes(ver: Bool) {
    NSAnimationContext.runAnimationGroup { c in
      c.duration = 0.18
      for b in [fechar, tocar, aumentar] { b.animator().alphaValue = ver ? 1 : 0 }
    }
  }
  // click opens the full player; dragging repositions the mini player (position is saved)
  override func hitTest(_ p: NSPoint) -> NSView? {
    guard alphaValue > 0 else { return nil }   // hidden while the video is floating outside
    let local = convert(p, from: superview)
    if chaveDeTeste("YT_DEPURAR") != nil { NSLog("unfeed: hitTest local=\(local) bounds=\(bounds)") }
    for b in [fechar, tocar, aumentar] where b.frame.contains(local) { return b }
    return bounds.contains(local) ? self : nil
  }
  override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
  override func mouseDown(with e: NSEvent) {
    arrastou = false
    inicioArraste = e.locationInWindow
    origemInicio = frame.origin
  }
  override func mouseDragged(with e: NSEvent) {
    guard let pai = superview else { return }
    let dx = e.locationInWindow.x - inicioArraste.x, dy = e.locationInWindow.y - inicioArraste.y
    if abs(dx) + abs(dy) > 3 { arrastou = true }
    var o = NSPoint(x: origemInicio.x + dx, y: origemInicio.y + dy)
    setFrameOrigin(MolduraMini.dentro(o, frame.size, pai.bounds.size))
  }
  // same limits while dragging and at rest: any higher and the toolbar covers its buttons
  static func dentro(_ o: NSPoint, _ f: NSSize, _ s: NSSize) -> NSPoint {
    NSPoint(x: max(8, min(max(8, o.x), s.width - f.width - 20)), y: max(8, min(max(20, o.y), s.height - f.height - 60)))
  }
  override func mouseUp(with e: NSEvent) {
    if arrastou {
      guard let pai = superview else { return }
      // stores the distance to the nearest corner to maintain position if the window changes
      UserDefaults.standard.set([frame.minX / max(1, pai.bounds.width - frame.width), frame.minY / max(1, pai.bounds.height - frame.height)], forKey: "miniPosicao")
    } else { esperarSegundoClique(); aoClicar?() }
  }
  @objc func clicouFechar() { if chaveDeTeste("YT_DEPURAR") != nil { NSLog("unfeed: clicou fechar, tem acao=\(aoFechar != nil)") }; aoFechar?() }
  @objc func clicouTocar() { aoTocarPausar?() }
  @objc func clicouAumentar() { aoClicar?() }
}

// ---------- queue list (opens in a popover via the toolbar button) ----------
final class ListaFila: NSViewController, NSTableViewDataSource, NSTableViewDelegate {
  weak var dono: Janela?
  let tabela = NSTableView()
  let vazio = NSTextField(labelWithString: "")
  let titulo = NSTextField(labelWithString: tr("Fila"))
  let limpar = NSButton(title: tr("Limpar"), target: nil, action: nil)
  var mostrados: [String] = []
  // while dragging an item, incoming covers or titles wait until release (redraws would kill the drag)
  private var pendente = false
  var arrastando = false { didSet { if !arrastando, pendente { pendente = false; tabela.reloadData() } } }

  override func loadView() {
    let v = NSView(frame: NSRect(x: 0, y: 0, width: 380, height: 420))
    titulo.font = .systemFont(ofSize: 15, weight: .semibold)
    titulo.frame = NSRect(x: 16, y: 386, width: 200, height: 22)
    limpar.bezelStyle = .rounded
    limpar.controlSize = .small
    limpar.target = self
    limpar.action = #selector(limparTudo)
    limpar.frame = NSRect(x: 296, y: 384, width: 70, height: 24)
    let rolagem = NSScrollView(frame: NSRect(x: 0, y: 0, width: 380, height: 376))
    rolagem.hasVerticalScroller = true
    rolagem.drawsBackground = false
    let col = NSTableColumn(identifier: .init("item"))
    col.width = 380
    tabela.addTableColumn(col)
    tabela.headerView = nil
    tabela.rowHeight = 64
    tabela.backgroundColor = .clear
    tabela.style = .plain
    tabela.dataSource = self
    tabela.delegate = self
    tabela.target = self
    tabela.selectionHighlightStyle = .none
    tabela.intercellSpacing = .zero
    rolagem.documentView = tabela
    vazio.alignment = .center
    vazio.textColor = .secondaryLabelColor
    vazio.lineBreakMode = .byWordWrapping
    vazio.maximumNumberOfLines = 6
    vazio.frame = NSRect(x: 30, y: 140, width: 320, height: 100)
    [titulo, limpar, rolagem, vazio].forEach(v.addSubview)
    view = v
  }
  func recarregar() {
    let n = dono?.fila.count ?? 0
    titulo.stringValue = n == 0 ? tr("Fila") : tr("Fila") + " (\(n))"
    vazio.isHidden = n > 0
    //with a video playing, specifies: the first in line starts immediately and is not kept in the list
    let agora = dono?.tituloTocando ?? ""
    vazio.stringValue = (agora.isEmpty ? "" : tr("Tocando agora") + ": \(agora)\n\n") + tr("Nada na fila. Passe o mouse numa capa e clique no botão de fila, ou use os 3 pontinhos do vídeo.")
    limpar.isHidden = n == 0
    //removed one or moved one: animates only that row; anything else redraws
    let antes = mostrados, atuais = dono?.fila.map { $0.id } ?? []
    mostrados = atuais
    if arrastando, antes == atuais { pendente = true; return }
    let calmo = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    if antes.count == atuais.count + 1, let i = antes.indices.first(where: { $0 >= atuais.count || antes[$0] != atuais[$0] }),
       Array(antes[..<i] + antes[(i + 1)...]) == atuais {
      tabela.removeRows(at: [i], withAnimation: calmo ? [] : [.effectFade, .slideUp]); return
    }
    if antes.count == atuais.count, let a = antes.indices.first(where: { antes[$0] != atuais[$0] }), let b = antes.indices.last(where: { antes[$0] != atuais[$0] }) {
      for (de, para) in [(a, b), (b, a)] {
        var t = antes; t.insert(t.remove(at: de), at: para)
        if t == atuais { tabela.moveRow(at: de, to: para); return }
      }
    }
    tabela.reloadData()
  }
  func numberOfRows(in t: NSTableView) -> Int { dono?.fila.count ?? 0 }
  func tableView(_ t: NSTableView, viewFor c: NSTableColumn?, row: Int) -> NSView? {
    guard let item = dono?.fila[row] else { return nil }
    let celula = LinhaFila(frame: NSRect(x: 0, y: 0, width: 380, height: 64))
    celula.lista = self
    let alca = NSImageView(image: NSImage(systemSymbolName: "line.3.horizontal", accessibilityDescription: tr("Arraste pra mudar a ordem"))!)
    alca.contentTintColor = .secondaryLabelColor
    alca.frame = NSRect(x: 12, y: 22, width: 18, height: 20)
    let capa = NSImageView(frame: NSRect(x: 40, y: 8, width: 85, height: 48))
    capa.imageScaling = .scaleProportionallyUpOrDown
    capa.wantsLayer = true
    capa.layer?.cornerRadius = 6
    capa.layer?.masksToBounds = true
    if let img = Capas.prontas.object(forKey: item.id as NSString) { capa.image = img } else { baixarCapa(item.id) }
    let t1 = NSTextField(labelWithString: item.titulo.isEmpty ? tr("Carregando…") : item.titulo)
    t1.font = .systemFont(ofSize: 12.5, weight: .medium)
    t1.lineBreakMode = .byTruncatingTail
    t1.maximumNumberOfLines = 2
    t1.cell?.wraps = true
    t1.toolTip = item.titulo
    t1.frame = NSRect(x: 135, y: 24, width: 192, height: 34)
    let t2 = NSTextField(labelWithString: item.canal)
    t2.font = .systemFont(ofSize: 11)
    t2.textColor = .secondaryLabelColor
    t2.lineBreakMode = .byTruncatingTail
    t2.frame = NSRect(x: 135, y: 6, width: 192, height: 16)
    let tirar = BotaoTirar(image: NSImage(systemSymbolName: "xmark", accessibilityDescription: tr("Tirar da fila"))!, target: self, action: #selector(tirarLinha(_:)))
    tirar.toolTip = tr("Tirar da fila")
    tirar.frame = NSRect(x: 334, y: 16, width: 32, height: 32)
    //the entire cover is the play button; the triangle appears only on hover
    let tocar = BotaoMini(image: NSImage(systemSymbolName: "play.circle.fill", accessibilityDescription: tr("Tocar agora"))!.withSymbolConfiguration(.init(pointSize: 22, weight: .regular))!, target: self, action: #selector(tocarBotao(_:)))
    tocar.isBordered = false
    tocar.contentTintColor = .white
    tocar.toolTip = tr("Tocar agora")
    tocar.frame = capa.frame
    tocar.alphaValue = 0
    celula.tocar = tocar
    [alca, capa, tocar, t1, t2, tirar].forEach(celula.addSubview)
    return celula
  }
  func baixarCapa(_ id: String) {
    guard let u = URL(string: "https://i.ytimg.com/vi/\(id)/mqdefault.jpg") else { return }
    URLSession.shared.dataTask(with: u) { [weak self] d, _, _ in
      guard let d = d, let img = NSImage(data: d) else { return }
      DispatchQueue.main.async {
        guard let self = self else { return }
        Capas.prontas.setObject(img, forKey: id as NSString)
        if self.arrastando { self.pendente = true; return }
        if let i = self.dono?.fila.firstIndex(where: { $0.id == id }) { self.tabela.reloadData(forRowIndexes: [i], columnIndexes: [0]) }
      }
    }.resume()
  }
  @objc func tirarLinha(_ b: NSButton) { let r = tabela.row(for: b); if r >= 0 { dono?.tirarDaFila(r) } }
  @objc func tocarBotao(_ b: NSButton) { let r = tabela.row(for: b); if r >= 0 { dono?.tocarDaFila(r) } }
  @objc func limparTudo() { dono?.limparFila() }
  func mover(_ de: Int, _ para: Int) { dono?.moverNaFila(de, para: para > de ? para + 1 : para) }
}

//a queue row: dragging anywhere immediately changes the order, with others making space
final class LinhaFila: NSView {
  weak var lista: ListaFila?
  weak var tocar: NSButton?
  private var arrastando = false
  private var inicio = NSPoint.zero
  private var dentro = false { didSet { pintar(); tocar?.animator().alphaValue = dentro ? 1 : 0 } }
  override init(frame: NSRect) { super.init(frame: frame); wantsLayer = true; layer?.cornerRadius = 8 }
  required init?(coder: NSCoder) { fatalError() }
  private func pintar() {
    effectiveAppearance.performAsCurrentDrawingAppearance {
      layer?.backgroundColor = arrastando ? NSColor.selectedContentBackgroundColor.withAlphaComponent(0.35).cgColor
        : dentro ? NSColor.labelColor.withAlphaComponent(0.07).cgColor : nil
    }
  }
  override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
  //text and cover do not swallow the mouse: everything that is not a button drags the row
  override func hitTest(_ p: NSPoint) -> NSView? { let v = super.hitTest(p); return v is NSButton ? v : (v == nil ? nil : self) }
  override func updateTrackingAreas() {
    super.updateTrackingAreas()
    trackingAreas.forEach(removeTrackingArea)
    addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
  }
  override func mouseEntered(with e: NSEvent) { dentro = true }
  override func mouseExited(with e: NSEvent) { dentro = false }
  override func resetCursorRects() { addCursorRect(bounds, cursor: .openHand) }
  override func mouseDown(with e: NSEvent) {
    inicio = e.locationInWindow
    if e.clickCount == 2, let l = lista { let r = l.tabela.row(for: self); if r >= 0 { l.dono?.tocarDaFila(r) } }
  }
  override func mouseDragged(with e: NSEvent) {
    guard let l = lista else { return }
    if !arrastando {
      guard abs(e.locationInWindow.y - inicio.y) > 4 else { return }
      arrastando = true; l.arrastando = true; pintar(); NSCursor.closedHand.push()
    }
    l.tabela.autoscroll(with: e)
    let total = l.tabela.numberOfRows, de = l.tabela.row(for: self)
    guard de >= 0, total > 1 else { return }
    let y = l.tabela.convert(e.locationInWindow, from: nil).y
    let para = max(0, min(total - 1, Int((y / l.tabela.rowHeight).rounded(.down))))
    if para != de { l.mover(de, para) }
  }
  private func soltar() {
    guard arrastando else { return }
    arrastando = false; pintar(); NSCursor.pop(); lista?.arrastando = false
  }
  override func mouseUp(with e: NSEvent) { soltar() }
  override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); if window == nil { soltar() } }
  override func menu(for e: NSEvent) -> NSMenu? {
    guard let l = lista, let d = l.dono else { return nil }
    let r = l.tabela.row(for: self), m = NSMenu()
    guard r >= 0 else { return nil }
    let id = d.fila[r].id
    //refetches the video on click: the queue may have advanced while the menu was open
    let naLinha = { [weak l] (f: @escaping (Int) -> Void) in { if let i = l?.dono?.fila.firstIndex(where: { $0.id == id }) { f(i) } } }
    m.autoenablesItems = false
    m.addItem(ItemAcao(tr("Tocar agora"), "play", naLinha { [weak l] i in l?.dono?.tocarDaFila(i) }))
    if r > 0 { m.addItem(ItemAcao(tr("Tocar em seguida"), "emseguida", naLinha { [weak l] i in l?.mover(i, 0) })) }
    if r < d.fila.count - 1 { m.addItem(ItemAcao(tr("Mandar pro fim"), "fila", naLinha { [weak l] i in if let n = l?.dono?.fila.count { l?.mover(i, n - 1) } })) }
    m.addItem(.separator())
    m.addItem(ItemAcao(tr("Tirar da fila"), "fechar", naLinha { [weak l] i in l?.dono?.tirarDaFila(i) }))
    return m
  }
}
//row close button: large area, always visible, with a circle appearing on hover
final class BotaoTirar: NSButton {
  convenience init(image: NSImage, target: AnyObject?, action: Selector) {
    self.init(frame: .zero)
    self.image = image.withSymbolConfiguration(.init(pointSize: 12, weight: .semibold))
    self.target = target; self.action = action
    isBordered = false; imagePosition = .imageOnly; contentTintColor = .secondaryLabelColor
    wantsLayer = true; layer?.cornerRadius = 16
  }
  override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
  override func updateTrackingAreas() {
    super.updateTrackingAreas()
    trackingAreas.filter { $0.owner === self }.forEach(removeTrackingArea)
    addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
  }
  override func mouseEntered(with e: NSEvent) {
    contentTintColor = .labelColor
    effectiveAppearance.performAsCurrentDrawingAppearance { layer?.backgroundColor = NSColor.labelColor.withAlphaComponent(0.14).cgColor }
  }
  override func mouseExited(with e: NSEvent) { contentTintColor = .secondaryLabelColor; layer?.backgroundColor = nil }
  override func resetCursorRects() { addCursorRect(bounds, cursor: .arrow) }
}

extension NSToolbarItem.Identifier {
  static let fila = NSToolbarItem.Identifier("fila")
  static let pip = NSToolbarItem.Identifier("pip")
}

extension Janela {
  var todasPaginas: [WKWebView] { Array(paginas.values) + [player, reserva].compactMap { $0 } }
  //dubbing language, subtitle language ("" = none) and quality. Previously disabled Portuguese stays disabled.
  static let linguas = [("pt", "Português"), ("en", "Inglês"), ("es", "Espanhol"), ("fr", "Francês"), ("it", "Italiano"), ("de", "Alemão"), ("ja", "Japonês"), ("ko", "Coreano"), ("zh-Hans", "Chinês simplificado"), ("zh-Hant", "Chinês tradicional")]
  static let qualidades = [("hd2160", "4K"), ("hd1440", "1440p"), ("hd1080", "1080p"), ("hd720", "720p"), ("large", "480p"), ("medium", "360p"), ("auto", "Automática")]
  static func pref(_ chave: String) -> String {
    let u = UserDefaults.standard
    if let v = u.string(forKey: chave) { return v == "nao" ? "" : v }
    return chave == "qualidade" ? "hd1080" : u.bool(forKey: "semPT") ? "" : linguaPadrao
  }
  //if no choice in Settings, uses the Mac language (or the one chosen for the app)
  static var linguaPadrao: String {
    if escolhaDeIdioma != "auto" { return idiomaAtual == .zh ? "zh-Hans" : idiomaAtual.rawValue }
    let inteiro = Locale.preferredLanguages.first ?? "en"
    let doMac = inteiro.lowercased().hasPrefix("zh") ? (chinesTradicional(inteiro) ? "zh-Hant" : "zh-Hans") : String(inteiro.lowercased().prefix(2))
    return linguas.contains { $0.0 == doMac } ? doMac : "en"
  }
  static func prefsJSON() -> String { "{dub: '\(pref("dublagem"))', leg: '\(pref("legenda"))', qual: '\(pref("qualidade"))'}" }
  func mudarPref(_ chave: String, _ valor: String) {
    UserDefaults.standard.set(valor, forKey: chave)
    atualizarScripts(claro: claro)
    // the waiting player too: the next video opens in it
    for p in [player, reserva] { p?.evaluateJavaScript("window.telaPrefs && window.telaPrefs(\(Janela.prefsJSON()))") }
  }
  var pipAoSair: Bool { !UserDefaults.standard.bool(forKey: "semPiPAoSair") }

  var tituloTocando: String {
    (player?.title ?? "").replacingOccurrences(of: " - YouTube", with: "").replacingOccurrences(of: "^\\(\\d+\\) ", with: "", options: .regularExpression)
  }

  //---------- animations ----------
  //Layer-only, on top of the final state: the app is already in place when the animation starts,
  //so clicks, queue, and quick tab switching never wait for it.
  var semMovimento: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
  func animar(_ v: NSView, _ chave: String, de: Any, para: Any, _ duracao: Double) {
    let a = CABasicAnimation(keyPath: chave)
    a.fromValue = de; a.toValue = para; a.duration = duracao
    a.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 0.8, 0.2, 1)
    v.layer?.add(a, forKey: "unfeed." + chave)
  }
  func trocaDeAba(sai: NSView, entra: NSView, paraDireita: Bool) {
    guard !semMovimento else { return }
    animar(sai, "opacity", de: 1, para: 0, 0.16)
    animar(entra, "opacity", de: 0, para: 1, 0.24)
    animar(entra, "transform.translation.x", de: paraDireita ? 18 : -18, para: 0, 0.24)
  }
  //scales up slightly from its center while appearing
  func surgir(_ v: NSView, escala: CGFloat, _ duracao: Double) {
    guard !semMovimento, let c = v.layer else { return }
    let dx = (0.5 - c.anchorPoint.x) * v.bounds.width * (1 - escala), dy = (0.5 - c.anchorPoint.y) * v.bounds.height * (1 - escala)
    let t = CATransform3DConcat(CATransform3DMakeScale(escala, escala, 1), CATransform3DMakeTranslation(dx, dy, 0))
    animar(v, "opacity", de: 0, para: 1, duracao)
    animar(v, "transform", de: NSValue(caTransform3D: t), para: NSValue(caTransform3D: CATransform3DIdentity), duracao)
  }

  func atualizarScripts(claro: Bool) {
    Janela.porScript(conteudo, claro: claro)
    Janela.porScript(conteudoPlayer, claro: claro, player: true, parado: retomarPausado)
  }

  //Settings, account switching and the like open inside the tab, but are transient:
  //upon returning to the tab, it goes back to its page
  func paginaPassageira(_ v: WKWebView) -> Bool {
    guard let u = v.url, let h = u.host?.lowercased() else { return false }
    if h == "accounts.google.com" || h == "myaccount.google.com" { return true }
    guard h.hasSuffix("youtube.com"), h != "music.youtube.com" else { return false }
    return ["/account", "/channel_switcher", "/logout", "/paid_memberships", "/premium"].contains { u.path.hasPrefix($0) }
  }
  func voltarSePassageira(_ v: WKWebView, _ caminho: String) {
    if paginaPassageira(v) { v.load(URLRequest(url: enderecoDaAba(caminho))) }
  }

  //---------- single player ----------
  func caminhoDeVideo(_ u: URL) -> String? {
    guard hostDeDentro(u.host), u.host?.lowercased() != "music.youtube.com", u.path == "/watch",
          let itens = URLComponents(url: u, resolvingAgainstBaseURL: false)?.queryItems,
          let v = itens.first(where: { $0.name == "v" })?.value, idDeVideoValido(v) else { return nil }
    var c = URLComponents(); c.path = "/watch"
    c.queryItems = itens.filter { ["v", "list", "index", "t"].contains($0.name) }
    return c.string
  }
  func novoPlayer() -> WKWebView {
    let p = Janela.novaPagina(conteudoPlayer)
    p.navigationDelegate = self
    p.uiDelegate = self
    p.underPageBackgroundColor = .black
    p.appearance = NSAppearance(named: claro ? .aqua : .darkAqua)
    olhos[ObjectIdentifier(p)] = [
      p.observe(\.url, options: [.new]) { [weak self, weak p] _, _ in
        guard let self = self, let p = p else { return }
        // last session's video was waiting, muted, and the user picked another one beside it: that one plays
        if self.retomarPausado, p === self.player, let id = idDoVideo(p.url), let antes = idDoVideo(self.videoPedido), id != antes {
          self.soltarVideo(); p.evaluateJavaScript("window.telaQuerTocar && window.telaQuerTocar()")
        }
        //video from the queue opened directly via the cover is removed from it to prevent replaying later
        guard p === self.player else { return }
        if let id = idDoVideo(p.url) { self.anotarTroca(id) }
        if let id = idDoVideo(p.url), let i = self.fila.firstIndex(where: { $0.id == id }) { self.tirarDaFila(i) }
        if p === self.web { self.marcarSecao() }
      },
      p.observe(\.canGoBack) { [weak self, weak p] _, _ in if let self = self, p === self.web { self.atualizarSetas() } },
      p.observe(\.canGoForward) { [weak self, weak p] _, _ in if let self = self, p === self.web { self.atualizarSetas() } },
    ]
    return p
  }
  func abrirVideo(_ caminho: String, mini: Bool = false) {
    guard let u = URL(string: SITE + caminho) else { return }
    Cronometro.comecar(caminho)
    let p: WKWebView
    videoPedido = u
    // a song and a video never play over each other (the last session's video opens paused, so the song goes on)
    if !retomarPausado || player != nil, let m = paginaMusica { pausarVideos(m) }
    // the next one of the queue changes in place: rebuilding the view would leave fullscreen and take the keyboard
    let eraGrande = player != nil && playerCheio && web === player && !cinema
    let eraMini = player != nil && !playerCheio && moldura.superview != nil
    // the player closed earlier is still loaded: the new video opens in it, like a click inside YouTube
    if player == nil, let r = reserva {
      reserva = nil
      player = r
      r.setAllMediaPlaybackSuspended(false)
      basePlayer = r.backForwardList.backList.count + (idDoVideo(r.url) == idDoVideo(u) ? 0 : 1)
      ligarRelogioTocando()
      r.evaluateJavaScript("window.telaFila && window.telaFila(\(fila.count))")
    }
    // opened from a list: Back returns to it, not to the video that was here before
    let base = player.map { $0.backForwardList.currentItem == nil ? 0 : $0.backForwardList.backList.count + (idDoVideo($0.url) == idDoVideo(u) ? 0 : 1) } ?? 0
    if let atual = player {
      p = atual
      soltarVideo()
      let id = idDoVideo(u) ?? ""
      //same video, but now requested within a playlist: also switches, otherwise the playlist won't load
      let lista = { (x: URL?) in x.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "list" }?.value } }
      if idDoVideo(p.url) != id || (lista(u) != nil && lista(u) != lista(p.url)) {
        //page still loading (freshly opened app): requests the new video directly, replacing the other
        if p.isLoading { insistencias = 0; videoPedido = u; p.load(URLRequest(url: u)) }
        else { p.callAsyncJavaScript("return window.telaTocar ? await window.telaTocar(id, c) : false", arguments: ["id": id, "c": caminho], in: nil, in: .page) { [weak self, weak p] r in
          if case .success(let ok) = r, (ok as? Bool) == true { return }
          // another video was asked for meanwhile: this answer is late
          guard let self = self, let p = p, p === self.player, self.videoPedido == u else { return }
          p.load(URLRequest(url: u))
        } }
      } else {
        //the same video was already there, paused: the user chose it, so it plays
        let t = URLComponents(url: u, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "t" }?.value ?? ""
        p.evaluateJavaScript("window.telaGuardar && window.telaGuardar(false);" + (t.isEmpty ? "" : "window.telaIrAoTempo && window.telaIrAoTempo(\(textoJS(t)));") + Janela.jsTocar)
      }
    } else {
      p = novoPlayer()
      player = p
      basePlayer = 0
      if retomarPausado { Janela.mudo(p, true) }
      insistencias = 0
      videoPedido = u
      p.load(URLRequest(url: u))
      vigiarAbertura(p)
      ligarRelogioTocando()
    }
    if mini { if !eraMini { encolherPlayer() } } else if !eraGrande { abrirPlayerGrande(); basePlayer = base }
    atualizarBotaoPiP()
  }
  //sometimes the video page fails to load (black screen): retries up to twice without requiring the user to close and reopen
  func vigiarAbertura(_ p: WKWebView) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self, weak p] in
      guard let self = self, let p = p, p === self.player, p.backForwardList.currentItem == nil else { return }
      self.insistirNoVideo(p)
    }
  }
  func insistirNoVideo(_ p: WKWebView) {
    guard p === player, insistencias < 2, let u = videoPedido else { return }
    insistencias += 1
    p.load(URLRequest(url: u))
    vigiarAbertura(p)
  }
  //corner to full size: the video itself grows from its current position, and the page opens around it.
  //A placeholder image holds the spot while the page redraws (about 50 ms) to prevent flickering.
  func crescerPlayer() {
    guard let p = player, moldura.superview != nil, moldura.alphaValue > 0, !semMovimento, !crescendo else { if !crescendo { abrirPlayerGrande() }; return }
    let canto = moldura.frame, duracao = Janela.testando ? duracaoNoTeste : 0.34
    var foi = false
    crescendo = true
    let seguir = { [weak self] (img: NSImage?) in
      guard let self = self, !foi else { return }
      foi = true; self.crescendo = false
      guard self.player === p, self.moldura.superview != nil else { return }
      let foto = NSImageView(frame: canto)
      foto.image = img; foto.imageScaling = .scaleAxesIndependently
      foto.wantsLayer = true; foto.layer?.cornerRadius = 12; foto.layer?.masksToBounds = true
      let aba = self.paginas[self.abaAtual]
      self.abrirPlayerGrande(surgindo: false)
      if let a = aba { self.animar(a, "opacity", de: 1, para: 0, duracao) }
      p.alphaValue = 0
      self.fundo.addSubview(foto, positioned: .above, relativeTo: p)
      var chegou = false
      let voar = { [weak self] (v: NSRect?) in
        guard !chegou else { return }
        chegou = true
        guard let self = self, self.player === p else { foto.removeFromSuperview(); return }
        guard self.web === p else { p.alphaValue = 1; foto.removeFromSuperview(); return }   //changed mind midway
        p.alphaValue = 1
        if let v = v, v.width > 50, let c = p.layer { self.voarDe(canto, ate: v, c, p.isFlipped, p.bounds, duracao) } else { self.animar(p, "opacity", de: 0, para: 1, 0.24) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) { foto.removeFromSuperview() }
      }
      let js = "await new Promise(r => { requestAnimationFrame(() => requestAnimationFrame(r)); setTimeout(r, 120); }); const r = document.getElementById('movie_player').getBoundingClientRect(); return [r.left, r.top, r.width, r.height]"
      p.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { r in
        guard case .success(let x) = r, let q = x as? [Double], q.count == 4 else { voar(nil); return }
        let z = p.pageZoom, w = CGFloat(q[2]) * z, h = CGFloat(q[3]) * z
        voar(NSRect(x: CGFloat(q[0]) * z, y: p.bounds.height - CGFloat(q[1]) * z - h, width: w, height: h))
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { voar(nil) }
    }
    p.takeSnapshot(with: nil) { img, _ in seguir(img) }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { seguir(nil) }
  }
  //a: where the video was; b: where it sits on the full page (both measured from bottom to top)
  private func voarDe(_ a: NSRect, ate b: NSRect, _ c: CALayer, _ virado: Bool, _ tudo: NSRect, _ duracao: Double) {
    let sx = a.width / b.width, sy = a.height / b.height
    let ax = c.anchorPoint.x * tudo.width, ay = c.anchorPoint.y * tudo.height
    let t = CATransform3DConcat(CATransform3DMakeScale(sx, sy, 1),
                                CATransform3DMakeTranslation(a.minX - sx * b.minX - ax + sx * ax, a.minY - sy * b.minY - ay + sy * ay, 0))
    let deBaixo = c.contentsAreFlipped()
    let corte = deBaixo ? NSRect(x: b.minX, y: tudo.height - b.maxY, width: b.width, height: b.height) : b
    let m = CALayer()
    m.backgroundColor = NSColor.black.cgColor; m.anchorPoint = .zero; m.frame = tudo
    c.mask = m
    let anim = { (chave: String, de: Any, para: Any) -> CABasicAnimation in
      let x = CABasicAnimation(keyPath: chave)
      x.fromValue = de; x.toValue = para; x.duration = duracao
      x.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 0.8, 0.2, 1)
      return x
    }
    CATransaction.begin()
    CATransaction.setCompletionBlock { if c.mask === m { c.mask = nil } }
    c.add(anim("transform", NSValue(caTransform3D: t), NSValue(caTransform3D: CATransform3DIdentity)), forKey: "unfeed.transform")
    m.add(anim("position", NSValue(point: corte.origin), NSValue(point: tudo.origin)), forKey: "p")
    m.add(anim("bounds.size", NSValue(size: corte.size), NSValue(size: tudo.size)), forKey: "b")
    m.add(anim("cornerRadius", 12 / max(0.05, sx), 0), forKey: "c")
    CATransaction.commit()
  }
  //Fullscreen only opens with a real gesture. So the user's 2 clicks are forwarded to the video after it finishes
  //growing, and opening is handled by YouTube's own double click, just like the large video. If the app talks to the
  //page right then, WebKit consumes the gesture and refuses: hence the check and retry.
  func telaCheiaAoCrescer(_ p: WKWebView, _ voltas: Int = 0, _ vezes: Int = 3) {
    guard player === p, voltas < 60, vezes > 0 else { return }
    guard p.window === window, p.fullscreenState == .notInFullscreen else { return }
    guard web === p, !crescendo, p.alphaValue == 1, p.layer?.mask == nil, p.layer?.animation(forKey: "unfeed.transform") == nil else {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) { [weak self] in self?.telaCheiaAoCrescer(p, voltas + 1, vezes) }
      return
    }
    let js = "(()=>{const r=document.getElementById('movie_player').getBoundingClientRect();return document.fullscreenElement||document.webkitFullscreenElement?[]:[r.left+r.width/2,r.top+r.height/3]})()"
    p.evaluateJavaScript(js) { [weak self] r, _ in
      guard let self = self, self.web === p, let n = p.window?.windowNumber, let q = r as? [Double], q.count == 2 else { return }
      let x = CGFloat(q[0]) * p.pageZoom, y = CGFloat(q[1]) * p.pageZoom
      let ponto = p.convert(NSPoint(x: x, y: p.isFlipped ? y : p.bounds.height - y), to: nil)
      for k in 1...2 { for t in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        guard let e = NSEvent.mouseEvent(with: t, location: ponto, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: n, context: nil, eventNumber: 0, clickCount: k, pressure: 1) else { continue }
        if t == .leftMouseDown { p.mouseDown(with: e) } else { p.mouseUp(with: e) }
      } }
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in self?.telaCheiaAoCrescer(p, 0, vezes - 1) }
    }
  }
  func abrirPlayerGrande(surgindo: Bool = true) {
    guard let p = player else { return }
    if caidas.remove(ObjectIdentifier(p)) != nil { recuperarPlayer(p) }   // its page had fallen too many times in a row
    if emPiP { sairPiPAoVoltar() }   // one place for the video: the big page, not a black page with the video floating outside
    if cinema { sairCinema() }
    if web !== p { pausarVideos(web) }
    if !playerCheio { basePlayer = p.backForwardList.backList.count }   // Back returns to the list it is covering
    moldura.removeFromSuperview()
    p.removeFromSuperview()
    p.wantsLayer = true
    p.layer?.cornerRadius = 0
    p.frame = fundo.bounds
    p.autoresizingMask = [.width, .height]
    p.alphaValue = 1
    fundo.addSubview(p, positioned: .below, relativeTo: alca)
    if !playerCheio && surgindo { surgir(p, escala: 0.98, 0.24) }
    for v in paginas.values { v.alphaValue = 0 }
    playerCheio = true
    marcarDescanso()
    web = p
    p.evaluateJavaScript("window.telaMini && window.telaMini(false)")
    aplicarTemaNaJanela()
    atualizarSetas()
    marcarSecao()
    avisarAlturaDaBarra(forcar: true, em: p)
    window?.makeFirstResponder(p)
  }
  //the player turns into a corner rectangle over the tab and keeps playing
  func encolherPlayer() {
    guard let p = player else { return }
    if cinema { sairCinema() }
    let jaMini = moldura.superview != nil
    playerCheio = false
    let aba = paginas[abaAtual] ?? criarPagina(abaAtual)
    if web === p {
      web = aba
      mostrar(aba)
    }
    let largura: CGFloat = 384, altura: CGFloat = 216
    moldura.frame = NSRect(x: 0, y: 0, width: largura, height: altura)
    p.layer?.mask = nil; p.layer?.removeAllAnimations()
    moldura.encaixar(p)
    p.alphaValue = 1
    moldura.alphaValue = emPiP ? 0 : 1
    moldura.aoClicar = { [weak self] in self?.crescerPlayer() }
    moldura.aoFechar = { [weak self] in self?.fecharPlayer() }
    moldura.aoTocarPausar = { [weak self] in self?.tocarOuPausar() }
    moldura.aoClicarDireito = { [weak self] in if let s = self { s.abrirMenu(s.menuDoMini()) } }
    moldura.aoClicarDuplo = { [weak self, weak p] in if let p = p { self?.telaCheiaAoCrescer(p) } }
    moldura.aoClicarDuploDireito = { [weak self] in self?.alternarPiP() }
    fundo.addSubview(moldura, positioned: .below, relativeTo: alca)
    posicionarMini()
    if !jaMini { surgir(moldura, escala: 0.94, 0.24) }
    p.evaluateJavaScript("window.telaMini && window.telaMini(true)")
    atualizarEstadoMini()
    aplicarTemaNaJanela()
    atualizarSetas()
    marcarSecao()
    window?.makeFirstResponder(aba)
  }
  func posicionarMini() {
    guard moldura.superview != nil else { return }
    let s = fundo.bounds, f = moldura.frame
    let pos = UserDefaults.standard.array(forKey: "miniPosicao") as? [Double] ?? [1, 0]
    moldura.setFrameOrigin(MolduraMini.dentro(NSPoint(x: CGFloat(pos[0]) * (s.width - f.width), y: CGFloat(pos[1]) * (s.height - f.height)), f.size, s.size))
  }
  func fecharPlayer() {
    guard let p = player else { return }
    if cinema { sairCinema() }
    p.evaluateJavaScript("window.telaSairPiP && window.telaSairPiP()")
    pausarVideos(p)
    let estavaGrande = web === p
    if moldura.superview != nil && !semMovimento {
      //the closed mini player fades out slightly; the app applies the new frame immediately without waiting
      let velha = moldura
      moldura = MolduraMini(frame: .zero)
      velha.aoClicar = nil; velha.aoFechar = nil; velha.aoTocarPausar = nil
      velha.aoClicarDireito = nil; velha.aoClicarDuplo = nil; velha.aoClicarDuploDireito = nil
      NSAnimationContext.runAnimationGroup({ c in c.duration = 0.16; velha.animator().alphaValue = 0 }) { [weak self] in
        guard let self = self else { return }
        velha.removeFromSuperview()
        if p.superview == nil || p !== self.player { p.removeFromSuperview() }   // reopened meanwhile: it is on screen
      }
    } else {
      moldura.removeFromSuperview()
      p.removeFromSuperview()
    }
    let preso = retomarPausado   // last session's video, closed without playing: its page is locked, so it goes
    player = nil
    if preso || p.isLoading {   // not worth keeping: it stops here, before it can start playing with no player on screen
      olhos[ObjectIdentifier(p)] = nil
      p.navigationDelegate = nil; p.uiDelegate = nil
      p.stopLoading(); p.setAllMediaPlaybackSuspended(true)
    } else { guardarPlayer(p) }
    if preso { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in self?.adiantarPlayer() } }
    playerCheio = false
    //the video is gone: without this the app thought the floating player was still open and wouldn't open another
    emPiP = false; videoTocando = false
    saindoPiPPorNos = false
    relogioTocando?.invalidate(); relogioTocando = nil
    UserDefaults.standard.removeObject(forKey: "tocando")
    if retomarPausado { retomarPausado = false; atualizarScripts(claro: claro) }
    if estavaGrande {
      let aba = paginas[abaAtual] ?? criarPagina(abaAtual)
      web = aba
      mostrar(aba)
      aplicarTemaNaJanela()
      atualizarSetas()
      marcarSecao()
      window?.makeFirstResponder(aba)
    }
    atualizarBotaoPiP()
  }
  static let jsTocar = "(function(){var p=document.getElementById('movie_player'),v=p&&p.querySelector('video');if(v&&v.paused&&p.playVideo){p.playVideo();if(v.paused)v.play().catch(function(){})}})()"
  func tocarOuPausar() {
    soltarVideo()
    //checks the video itself: during an ad, the YouTube player state corresponds to the subsequent video (-1)
    player?.evaluateJavaScript("(function(){var p=document.getElementById('movie_player'),v=p&&p.querySelector('video');if(!v||!p.playVideo)return -1;if(!v.paused){p.pauseVideo();v.pause();return 2}p.playVideo();if(v.paused)v.play().catch(function(){});return 1})()") { [weak self] r, _ in
      if let n = r as? Int { self?.moldura.mostrarTocando(n == 1) }
    }
  }
  func atualizarEstadoMini() {
    player?.evaluateJavaScript("(function(){var p=document.getElementById('movie_player');var v=p&&p.querySelector('video');return !!(v&&!v.paused&&!v.ended)})()") { [weak self] r, _ in
      self?.moldura.mostrarTocando((r as? Bool) ?? false)
    }
  }

  //saves the video and timestamp every 5 seconds: if the app closes, it resumes from there
  func ligarRelogioTocando() {
    relogioTocando?.invalidate()
    relogioTocando = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
      guard let self = self, let p = self.player else { return }
      p.evaluateJavaScript("window.telaEstado ? window.telaEstado() : null") { r, _ in
        // closed meanwhile: writing now would bring the closed video back on the next launch
        guard p === self.player, let d = r as? [String: Any], let id = d["id"] as? String, idDeVideoValido(id) else { return }
        //time is ignored during ads: keeps the previously saved timestamp for this video
        let antes = UserDefaults.standard.dictionary(forKey: "tocando")
        let t = (d["t"] as? Double) ?? ((antes?["id"] as? String) == id ? (antes?["t"] as? Double) ?? 0 : 0)
        if (antes?["id"] as? String) != id || (antes?["t"] as? Double) != t { UserDefaults.standard.set(["id": id, "t": t], forKey: "tocando") }
        if self.moldura.superview != nil { self.moldura.mostrarTocando((d["tocando"] as? Bool) ?? false) }
      }
    }
  }
  //app opened: the previous video reappears in the corner, paused at the same spot
  static var semRetomar = false   //opened via YouTube link: plays the linked video, not the previous one
  func retomarVideoDeAntes() {
    guard !Janela.semRetomar, let d = UserDefaults.standard.dictionary(forKey: "tocando"), let id = d["id"] as? String, idDeVideoValido(id) else { return }
    let t = Int((d["t"] as? Double) ?? 0)
    retomarPausado = true
    atualizarScripts(claro: claro)
    abrirVideo("/watch?v=\(id)" + (t > 5 ? "&t=\(t)s" : ""), mini: true)
  }

  //audio for the entire video page is muted until it stops: muted by the Mac so not a single piece escapes
  static func mudo(_ v: WKWebView, _ ligar: Bool) {
    let s = NSSelectorFromString("_setPageMuted:")
    guard v.responds(to: s), let f = v.method(for: s) else { return }
    unsafeBitCast(f, to: (@convention(c) (AnyObject, Selector, UInt) -> Void).self)(v, s, ligar ? 1 : 0)
  }
  //the user requested playback (or the video stopped): audio returns and the video responds normally
  func soltarVideo() {
    guard retomarPausado else { return }
    retomarPausado = false
    atualizarScripts(claro: claro)
    player?.evaluateJavaScript("window.telaSoltar && window.telaSoltar()")
    if let p = player { Janela.mudo(p, false) }
  }

  // ---------- queue ----------
  func adicionarNaFila(_ d: [String: Any], de origem: WKWebView? = nil) {
    guard let id = d["id"] as? String, idDeVideoValido(id) else { return }
    //with nothing playing, the first one starts right away (like Spotify)
    if player == nil && fila.isEmpty { abrirVideo("/watch?v=\(id)", mini: true); avisarNaPagina(tr("Tocando agora"), origem); return }
    if idDoVideo(player?.url) == id { avisarNaPagina(tr("Já está tocando"), origem); return }
    if fila.contains(where: { $0.id == id }) { avisarNaPagina(tr("Já está na fila"), origem); return }
    let item = ItemFila(id: id, titulo: (d["titulo"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                        canal: (d["canal"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines))
    fila.append(item)
    filaMudou()
    if item.titulo.isEmpty || item.canal.isEmpty { completarDados(id) }
    avisarNaPagina(tr("Adicionado à fila"), origem)
    //the previous video had already ended: plays the newly added one instead of waiting for a past end
    player?.evaluateJavaScript("window.telaAcabou ? window.telaAcabou() : false") { [weak self] r, _ in
      if (r as? Bool) == true, self?.fila.first?.id == id { self?.videoAcabou() }
    }
  }
  //the queue grew (one video, several at once or a playlist): the toolbar button bounces, so it is clear where they went
  private func pularBotaoDaFila() {
    guard !semMovimento else { return }
    filaBotao.wantsLayer = true
    guard let c = filaBotao.layer else { return }
    let x = (0.5 - c.anchorPoint.x) * filaBotao.bounds.width, y = (0.5 - c.anchorPoint.y) * filaBotao.bounds.height
    let a = CAKeyframeAnimation(keyPath: "transform")
    a.values = [1, 0.72, 1.12, 1].map { (e: CGFloat) in
      NSValue(caTransform3D: CATransform3DConcat(CATransform3DMakeScale(e, e, 1), CATransform3DMakeTranslation(x * (1 - e), y * (1 - e), 0)))
    }
    a.keyTimes = [0, 0.25, 0.65, 1]; a.duration = 0.32
    a.timingFunctions = Array(repeating: CAMediaTimingFunction(name: .easeInEaseOut), count: 3)
    c.add(a, forKey: "unfeed.pulo")
  }
  func avisarNaPagina(_ texto: String, _ origem: WKWebView?) {
    origem?.evaluateJavaScript("window.telaAviso && window.telaAviso(\(textoJS(texto)))")
  }
  //title and channel via YouTube oEmbed when the cover didn't provide them
  func completarDados(_ id: String) {
    guard let u = URL(string: "https://www.youtube.com/oembed?format=json&url=https%3A%2F%2Fwww.youtube.com%2Fwatch%3Fv%3D" + id) else { return }
    URLSession.shared.dataTask(with: u) { [weak self] d, _, _ in
      guard let d = d, let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return }
      DispatchQueue.main.async {
        guard let self = self, let i = self.fila.firstIndex(where: { $0.id == id }) else { return }
        if self.fila[i].titulo.isEmpty { self.fila[i].titulo = j["title"] as? String ?? "" }
        if self.fila[i].canal.isEmpty { self.fila[i].canal = j["author_name"] as? String ?? "" }
        self.filaMudou()
      }
    }.resume()
  }
  func filaMudou() {
    Fila.salvar(fila)
    let n = fila.count
    filaBotao.toolTip = n == 0 ? tr("Fila (vazia)") : tr("Fila") + ": " + (n == 1 ? tr("1 vídeo") : String(format: tr("%d vídeos"), n))
    filaBotao.title = n == 0 ? "" : "\(n)"
    filaBotao.imagePosition = n == 0 ? .imageOnly : .imageLeading
    filaBotao.sizeToFit()
    if let antes = filaContada, n > antes { pularBotaoDaFila() }
    filaContada = n
    if popoverFila?.isShown == true || Janela.testando { (popoverFila?.contentViewController as? ListaFila)?.recarregar() }
    player?.evaluateJavaScript("window.telaFila && window.telaFila(\(n))")
  }
  func tirarDaFila(_ i: Int) { guard fila.indices.contains(i) else { return }; fila.remove(at: i); filaMudou() }
  func limparFila() { fila.removeAll(); filaMudou() }
  func moverNaFila(_ de: Int, para: Int) {
    guard fila.indices.contains(de) else { return }
    let item = fila.remove(at: de)
    fila.insert(item, at: min(fila.count, de < para ? para - 1 : para))
    filaMudou()
  }
  func tocarDaFila(_ i: Int) {
    guard fila.indices.contains(i) else { return }
    let item = fila.remove(at: i)
    filaMudou()
    abrirVideo("/watch?v=\(item.id)", mini: !playerCheio && player != nil)
  }
  //video ended: plays the next in queue (before YouTube's "up next")
  func videoAcabou() {
    guard !fila.isEmpty else { return }
    let item = fila.removeFirst()
    filaMudou()
    abrirVideo("/watch?v=\(item.id)", mini: !playerCheio)
  }
  //---------- previous and next video ----------
  //every video that goes through the player is noted: back walks the list, next returns to where it was, then the queue
  func anotarTroca(_ id: String) {
    defer { Troca.atual = id; avisarAnterior() }
    guard let antes = Troca.atual, antes != id else { return }
    if Troca.pedido == id { Troca.pedido = nil; return }
    Troca.pedido = nil
    Troca.antes.append(antes); Troca.depois = []
    if Troca.antes.count > 50 { Troca.antes.removeFirst() }
  }
  func avisarAnterior() { player?.evaluateJavaScript("window.telaTemAnterior && window.telaTemAnterior(\(!Troca.antes.isEmpty))") }
  func videoAnterior() {
    guard player != nil, let id = Troca.antes.popLast() else { return }
    if let a = Troca.atual { Troca.depois.append(a) }
    Troca.pedido = id
    abrirVideo("/watch?v=\(id)", mini: !playerCheio)
  }
  func proximoVideo() {
    guard let p = player else { return }
    if let id = Troca.depois.popLast() {
      if let a = Troca.atual { Troca.antes.append(a) }
      Troca.pedido = id
      abrirVideo("/watch?v=\(id)", mini: !playerCheio)
    } else if !fila.isEmpty { videoAcabou() }
    else { soltarVideo(); p.evaluateJavaScript("(function(){var p=document.getElementById('movie_player');if(p&&p.nextVideo)p.nextVideo()})()") }
  }
  @objc func mostrarFila(_ sender: Any?) {
    if let p = popoverFila, p.isShown { p.close(); return }
    let lista = ListaFila()
    lista.dono = self
    let p = NSPopover()
    p.behavior = .transient
    p.contentViewController = lista
    p.contentSize = NSSize(width: 380, height: 420)
    popoverFila = p
    lista.recarregar()
    if filaBotao.window != nil {
      p.show(relativeTo: filaBotao.bounds, of: filaBotao, preferredEdge: .minY)
    } else if let v = window?.contentView {
      p.show(relativeTo: NSRect(x: v.bounds.width - 300, y: v.bounds.height - 60, width: 1, height: 1), of: v, preferredEdge: .minY)
    }
  }

  //---------- Picture in Picture ----------
  @objc func alternarPiP() {
    guard let p = player else { return }
    if emPiP { sairPiPAoVoltar(); return }   // the button turns it off: the video goes back to where it was, not to the full page
    p.evaluateJavaScript("window.telaPiP ? window.telaPiP() : null")
  }
  // Leaving the app is not enough: with Finder or a chat in front, the video is still in sight.
  // It floats when the window is gone from view: covered whole, minimized, hidden or in another Space.
  func vigiarCobertura() {
    vigiaCobertura?.invalidate(); vezesCoberta = 0
    guard pipAoSair, player != nil else { return }
    vigiaCobertura = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] t in
      guard let self = self, self.pipAoSair, self.player != nil else { t.invalidate(); return }
      // paused, or floating already: asking the Mac for the list of windows three times a second would be for nothing
      if self.emPiP || !self.videoTocando { self.vezesCoberta = 0; return }
      // two looks in a row: a window passing by in an animation does not count
      self.vezesCoberta = self.todaCoberta() ? self.vezesCoberta + 1 : 0
      if self.vezesCoberta == 2 { self.entrarPiP() }
    }
    vigiaCobertura?.tolerance = 0.1
  }
  func pararDeVigiar() { vigiaCobertura?.invalidate(); vigiaCobertura = nil; vezesCoberta = 0 }
  func entrarPiP() {
    player?.evaluateJavaScript("window.telaPiPSeTocando ? window.telaPiPSeTocando() : null")
  }
  func todaCoberta() -> Bool {
    guard let w = window else { return false }
    if w.isMiniaturized || !w.isVisible || NSApp.isHidden { return true }
    // front to back, only what is in this Space; the bounds do not need any permission
    guard let l = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else { return false }
    let caixa = { (d: [String: Any]) -> CGRect? in (d[kCGWindowBounds as String] as? NSDictionary).flatMap { CGRect(dictionaryRepresentation: $0) } }
    guard let i = l.firstIndex(where: { ($0[kCGWindowNumber as String] as? Int) == w.windowNumber }), let nossa = caixa(l[i]) else { return true }
    let meu = Int(ProcessInfo.processInfo.processIdentifier)
    let naFrente = l[..<i].filter {
      ($0[kCGWindowLayer as String] as? Int) == 0 && ($0[kCGWindowAlpha as String] as? Double ?? 1) > 0.9 && ($0[kCGWindowOwnerPID as String] as? Int) != meu
    }.compactMap(caixa)
    return Janela.cobertura(nossa, naFrente) >= 0.97   // rounded corners and a sliver at the edge do not count
  }
  // how much of the window is under the others, all together, looking at a grid of points
  static func cobertura(_ r: CGRect, _ outras: [CGRect]) -> Double {
    let perto = outras.filter { $0.intersects(r) }; if perto.isEmpty { return 0 }
    let n = 24; var dentro = 0
    for x in 0..<n { for y in 0..<n {
      let p = CGPoint(x: r.minX + r.width * (CGFloat(x) + 0.5) / CGFloat(n), y: r.minY + r.height * (CGFloat(y) + 0.5) / CGFloat(n))
      if perto.contains(where: { $0.contains(p) }) { dentro += 1 }
    } }
    return Double(dentro) / Double(n * n)
  }
  func sairPiPAoVoltar() {
    guard emPiP, let p = player else { return }
    saindoPiPPorNos = true
    p.evaluateJavaScript("window.telaSairPiP && window.telaSairPiP()")
  }
  func atualizarBotaoPiP() {
    botaoPiP?.isEnabled = player != nil
    botaoPiP?.image = icone("pip", tr("Vídeo flutuante"), cheio: emPiP)
  }

  //---------- top tab style ----------
  var estiloDasAbas: String { UserDefaults.standard.string(forKey: "abasEstilo") ?? "icone" }
  func itensEstiloAbas() -> [NSMenuItem] {
    [("icone", "Só ícone"), ("ambos", "Ícone e texto"), ("texto", "Só texto")].map { (chave, nome) in
      let i = NSMenuItem(title: tr(nome), action: #selector(escolherEstiloAbas(_:)), keyEquivalent: "")
      i.target = self; i.representedObject = chave; i.state = estiloDasAbas == chave ? .on : .off
      return i
    }
  }
  @objc func escolherEstiloAbas(_ m: NSMenuItem) {
    guard let c = m.representedObject as? String else { return }
    UserDefaults.standard.set(c, forKey: "abasEstilo")
    montarAbas()
  }

  //---------- new account menu settings ----------
  func itensLavs() -> [NSMenuItem] {
    let pip = NSMenuItem(title: tr("Vídeo flutuante sozinho"), action: #selector(alternarPiPAoSair), keyEquivalent: "")
    pip.target = self; pip.state = pipAoSair ? .on : .off
    pip.image = NSImage(systemSymbolName: "pip", accessibilityDescription: nil)
    return [pip]
  }
  @objc func alternarPiPAoSair() { UserDefaults.standard.set(pipAoSair, forKey: "semPiPAoSair") }

  // new page notices
  func recebeuLavs(_ acao: String, _ d: [String: Any], de origem: WKWebView?) -> Bool {
    switch acao {
    case "video":
      if let c = d["caminho"] as? String, let u = URL(string: SITE + c), let limpo = caminhoDeVideo(u) { abrirVideo(limpo) }
    case "naAba":
      // channel, playlist, etc. link clicked inside player: opens in tab and video moves to corner
      if let c = d["caminho"] as? String { abrirNaAba(c, ponto: d["ponto"] as? [String: Any]) }
    case "trechos": if origem === player, let id = d["id"] as? String { buscarTrechos(id) }
    case "titulos": pediuTitulos(d, de: origem)
    case "visto": if origem === player, let id = d["id"] as? String { anotarVisto(id) }
    case "fila": adicionarNaFila(d, de: origem)
    case "variosnafila": porVariosNaFila(d["videos"] as? [[String: Any]] ?? [])
    case "baixar": pedirBaixa(Janela.videosPedidos(d), texto: d["tipo"] as? String == "texto")
    case "baixarcapa": baixarCapas(Janela.videosPedidos(d))
    case "menu": pediuMenu(d, de: origem)
    case "salvargrupo": salvarGrupo(d)
    case "apagargrupo": if let n = d["nome"] as? String { apagarGrupo(n) }
    case "abrirgrupo": if let n = d["nome"] as? String { abrirGrupo(n) }
    case "montargrupo": montarGrupo(d["nome"] as? String ?? "")
    case "visita": anotarVisita(d)
    // saved or removed from Watch Later: if the user's tab is already open in the background, updates it
    case "mudouMaisTarde": 
      maisTarde?.cancel()
      let t = DispatchWorkItem { [weak self, weak origem] in
        if let s = self, let v = s.paginas["/playlist?list=WL"], v !== s.web, v !== origem { v.reload() }
      }
      maisTarde = t; DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: t)
    // unplayable video (member-only, removed, private) returned from "continue watching": disappears
    case "tocaAqui":
      if origem === player, !retomarPausado { origem?.evaluateJavaScript(Janela.jsTocar) }
    case "soltou": if origem === player { soltarVideo() }
    case "naoToca": if origem === player, moldura.superview != nil { fecharPlayer() }
    case "acabou": if origem === player { videoAcabou() }
    case "semrede":
      if let o = origem, let u = (d["url"] as? String).flatMap(URL.init(string:)), hostDeDentro(u.host) { faltouRede(o, u) }
    case "versaonova": atualizarApp()
    case "proximovideo": if origem === player { proximoVideo() }
    case "videoanterior": if origem === player { videoAnterior() }
    case "quantosNaFila":
      origem?.evaluateJavaScript("window.telaFila && window.telaFila(\(fila.count))")
      if origem === player { avisarAnterior() }
    case "tocou":
      let tocando = (d["tocando"] as? Bool) ?? false
      // a song and a video never play over each other, whoever starts
      if origem != nil, origem === paginaMusica { if tocando, videoTocando, let p = player { pausarVideos(p) }; break }
      if origem === player { videoTocando = tocando; moldura.mostrarTocando(tocando); if tocando, let m = paginaMusica { pausarVideos(m) } }
      if origem === player, d["tocando"] as? Bool == true { Cronometro.anotar("play") }
    case "pip":
      guard origem === player else { break }   // delayed notice for an already closed video
      let antes = emPiP
      emPiP = (d["ativo"] as? Bool) ?? false
      // floating outside, the corner one disappears (otherwise there were two places for the same video); when finished, it comes back
      if antes != emPiP { NSAnimationContext.runAnimationGroup { c in c.duration = 0.18; moldura.animator().alphaValue = emPiP ? 0 : 1 } }
      atualizarBotaoPiP()
      // exited floating via the back button (video keeps playing): Unfeed comes to the front with the large video.
      // If closed via the X (the playing video pauses as well), the video closes. If we removed it, nothing happens.
      if antes && !emPiP {
        if saindoPiPPorNos { saindoPiPPorNos = false }
        else if (d["fim"] as? Bool) == true {}   // video finished: queue continues, without closing or bringing the app to the front
        else if (d["fechar"] as? Bool) == true {
          // X on the floating window: closes the video for good
          fecharPlayer()
        } else {
          // window back button: app comes to the front with the large video
          if chaveDeTeste("YT_DEPURAR") == nil {   // the test copy never jumps forward
            NSApp.activate(ignoringOtherApps: true)
            window?.makeKeyAndOrderFront(nil)
          }
          abrirPlayerGrande()
        }
      }
    default: return false
    }
    return true
  }
}


// ---------- app Settings window (⌘,) ----------
// Mac Settings layout: card groups, name and explanation on the left, control aligned to the right.
// Fixed width and wrapping text, so no phrase reaches the edge.
final class Ajustes: NSWindowController {
  weak var dono: Janela?
  static let largura: CGFloat = 520, margem: CGFloat = 24, recuo: CGFloat = 14
  convenience init(dono: Janela) {
    let w = NSPanel(contentRect: NSRect(x: 0, y: 0, width: Ajustes.largura, height: 10), styleMask: [.titled, .closable], backing: .buffered, defer: false)
    w.title = tr("Ajustes do Unfeed")
    w.isReleasedWhenClosed = false
    self.init(window: w)
    self.dono = dono
    montar()
  }
  private func linha(_ nome: String, _ nota: String?, _ controle: NSView) -> NSView { Ajustes.linha(nome, nota, controle) }
  // a row and a card: the download window uses the same ones, so both always look alike
  static func linha(_ nome: String, _ nota: String?, _ controle: NSView) -> NSView {
    let l = NSTextField(labelWithString: tr(nome))
    l.font = .systemFont(ofSize: 13)
    let textos = NSStackView(views: [l])
    textos.orientation = .vertical
    textos.alignment = .leading
    textos.spacing = 2
    if let nota = nota {
      let n = NSTextField(wrappingLabelWithString: tr(nota))
      n.font = .systemFont(ofSize: 11)
      n.textColor = .secondaryLabelColor
      n.isSelectable = false
      n.preferredMaxLayoutWidth = 280
      n.widthAnchor.constraint(lessThanOrEqualToConstant: 280).isActive = true
      textos.addArrangedSubview(n)
    }
    controle.setAccessibilityLabel(tr(nome))
    let v = NSView()
    for x in [textos, controle] { x.translatesAutoresizingMaskIntoConstraints = false; v.addSubview(x) }
    controle.setContentHuggingPriority(.required, for: .horizontal)
    controle.setContentCompressionResistancePriority(.required, for: .horizontal)
    NSLayoutConstraint.activate([
      textos.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: Ajustes.recuo),
      textos.centerYAnchor.constraint(equalTo: v.centerYAnchor),
      textos.topAnchor.constraint(greaterThanOrEqualTo: v.topAnchor, constant: 10),
      textos.trailingAnchor.constraint(lessThanOrEqualTo: controle.leadingAnchor, constant: -16),
      controle.trailingAnchor.constraint(equalTo: v.trailingAnchor, constant: -Ajustes.recuo),
      controle.centerYAnchor.constraint(equalTo: v.centerYAnchor),
      v.heightAnchor.constraint(greaterThanOrEqualToConstant: 42),
    ])
    return v
  }
  static func cartao(_ linhas: [NSView]) -> NSBox {
    let dentro = largura - 2 * margem
    let cartao = NSBox()
    cartao.boxType = .custom
    cartao.titlePosition = .noTitle
    cartao.cornerRadius = 10
    cartao.borderWidth = 0
    cartao.contentViewMargins = .zero
    cartao.fillColor = NSColor(name: nil) { $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? NSColor(white: 1, alpha: 0.06) : NSColor(white: 0, alpha: 0.045) }
    let corpo = NSStackView()
    corpo.orientation = .vertical
    corpo.alignment = .leading
    corpo.spacing = 0
    for (i, l) in linhas.enumerated() {
      if i > 0 {
        let r = NSBox(); r.boxType = .separator
        corpo.addArrangedSubview(r)
        r.widthAnchor.constraint(equalToConstant: dentro - 2 * Ajustes.recuo).isActive = true
        r.leadingAnchor.constraint(equalTo: corpo.leadingAnchor, constant: Ajustes.recuo).isActive = true
      }
      corpo.addArrangedSubview(l)
      l.widthAnchor.constraint(equalToConstant: dentro).isActive = true
    }
    corpo.translatesAutoresizingMaskIntoConstraints = false
    cartao.contentView?.addSubview(corpo)
    if let c = cartao.contentView {
      NSLayoutConstraint.activate([corpo.topAnchor.constraint(equalTo: c.topAnchor), corpo.bottomAnchor.constraint(equalTo: c.bottomAnchor),
                                   corpo.leadingAnchor.constraint(equalTo: c.leadingAnchor), corpo.trailingAnchor.constraint(equalTo: c.trailingAnchor)])
    }
    cartao.widthAnchor.constraint(equalToConstant: dentro).isActive = true
    return cartao
  }
  private func chave(_ ligado: Bool, _ acao: @escaping (Bool) -> Void) -> NSView {
    let b = ChaveComAcao()
    b.controlSize = .small
    b.state = ligado ? .on : .off
    b.aoMudar = acao
    return b
  }
  private func botao(_ titulo: String, _ acao: @escaping () -> Void) -> NSView {
    let b = BotaoComAcao(title: tr(titulo), target: nil, action: nil)
    b.bezelStyle = .rounded; b.aoClicar = acao; b.target = b; b.action = #selector(BotaoComAcao.clicou)
    return b
  }
  private func campo(_ valor: String, _ exemplo: String, _ acao: @escaping (String) -> Void) -> NSView {
    let c = CampoComAcao(string: valor)
    c.placeholderString = tr(exemplo); c.aoMudar = acao; c.delegate = c
    c.widthAnchor.constraint(equalToConstant: 190).isActive = true
    return c
  }
  private func lista(_ opcoes: [(String, String)], _ atual: String, traduz: Bool = true, _ acao: @escaping (String) -> Void) -> NSView {
    let p = PopUpComAcao(frame: .zero, pullsDown: false)
    opcoes.forEach { p.addItem(withTitle: traduz ? tr($0.1) : $0.1); p.lastItem?.representedObject = $0.0 }
    if let i = opcoes.firstIndex(where: { $0.0 == atual }) { p.selectItem(at: i) }
    p.aoMudar = { if let v = $0.selectedItem?.representedObject as? String { acao(v) } }
    p.widthAnchor.constraint(equalToConstant: 150).isActive = true
    return p
  }
  func montar() {
    guard let d = dono, let w = window else { return }
    let pilha = NSStackView()
    pilha.orientation = .vertical
    pilha.alignment = .leading
    pilha.spacing = 8
    pilha.edgeInsets = NSEdgeInsets(top: 20, left: Ajustes.margem, bottom: 24, right: Ajustes.margem)
    func grupo(_ titulo: String, _ linhas: [NSView]) {
      if let ultimo = pilha.arrangedSubviews.last { pilha.setCustomSpacing(20, after: ultimo) }
      let t = NSTextField(labelWithString: tr(titulo))
      t.font = .systemFont(ofSize: 13, weight: .semibold)
      pilha.addArrangedSubview(t)
      pilha.addArrangedSubview(Ajustes.cartao(linhas))
    }
    let guardado = UserDefaults.standard
    let nova = Versao.disponivel.map { v in
      [linha(String(format: tr("Unfeed %@ disponível"), v), Atualizador.andando ? tr("Atualizando…") : String(format: tr("Você está na %@."), Versao.daqui) + " " + tr("O app fecha e abre de novo sozinho."),
             Atualizador.andando ? NSView() : botao("Atualizar o app") { d.atualizarApp() })]
    } ?? []
    grupo("Ajuda", nova + [
      linha("Guia do Unfeed", "Cliques, atalhos e o que o app faz sozinho.", botao("Abrir guia") { d.abrirGuia() }),
      linha("Atalhos de teclado", "Troque a tecla de cada ação.", botao("Mudar") { d.abrirAtalhos() }),
      linha("Boas-vindas", "As telas da primeira vez, com o login.", botao("Ver") { d.ajustesJanela?.window?.close(); d.window?.makeKeyAndOrderFront(nil); d.abrirBoasVindas() }),
      linha("Contar um problema", "Abre o formulário no GitHub já com a versão do app e do Mac. Pede uma conta de lá.", botao("Abrir") { Links.abrirNoNavegador([Versao.enderecoDoProblema]) }),
      linha("Avisar de versão nova", "Pergunta ao GitHub uma vez por dia. Você escolhe quando baixar.", chave(Versao.avisa) { d.mudarAvisoVersao($0) }),
    ])
    grupo("Links", [
      linha("Links do YouTube abrem aqui", "Os clicados em outros apps. O Mac pede pra confirmar, e os outros links seguem pro seu navegador.", chave(Links.ligado) { quer in
        Links.mudar(quer) { ok in d.ajustesJanela?.montar(); if !ok { d.avisoCurto(tr("O Mac não fez a troca")) } }
      }),
    ])
    grupo("Página do vídeo", (Bloqueio.existe ? [
      linha("Bloquear anúncios", "Com o uBlock Origin Lite. Recarrega as páginas.", chave(Bloqueio.ligado) { d.mudarBloqueio($0) }),
    ] : []) + [
      linha("Recomendações ao lado do vídeo", nil, chave(!d.semRecomendacoes) { if $0 == d.semRecomendacoes { d.alternarRecomendacoes() } }),
      linha("Comentários", nil, chave(!guardado.bool(forKey: "semComentarios")) { d.mudarOpcao("semComentarios", !$0, attr: "tela-sem-comentarios") }),
    ])
    grupo("Início e Inscrições", [
      linha("Mostrar Shorts", "Abrem como vídeo normal.", chave(guardado.bool(forKey: "comShorts")) { d.mudarOpcao("comShorts", $0, attr: "tela-com-shorts") }),
      linha("Esconder por palavra", "Vídeos com estas palavras no título somem. Separe com vírgula.", campo(Janela.palavras, "futebol, react") { d.mudarPalavras($0) }),
      linha("Título original", "Sem a tradução automática do YouTube.", chave(Janela.filtroLigado("original")) { d.mudarFiltro("original", $0) }),
      linha("Títulos sem isca", "Sem gritaria. O original aparece com o mouse em cima.", chave(Janela.filtroLigado("isca")) { d.mudarFiltro("isca", $0) }),
      linha("Esconder vídeos já vistos", "A partir de 90% assistido.", chave(Janela.filtroLigado("vistos")) { d.mudarFiltro("vistos", $0) }),
      linha("Esconder vídeos só de membros", nil, chave(Janela.filtroLigado("membros")) { d.mudarFiltro("membros", $0) }),
    ])
    grupo("Vídeo", [
      linha("Qualidade", "Ou a maior que o vídeo tiver.", lista(Janela.qualidades, Janela.pref("qualidade")) { d.mudarPref("qualidade", $0) }),
      linha("Dublagem", "Entra sozinha em vídeo de outra língua.", lista([("nao", "Áudio original")] + Janela.linguas, Janela.pref("dublagem").isEmpty ? "nao" : Janela.pref("dublagem")) { d.mudarPref("dublagem", $0) }),
      linha("Legenda", "Entra quando não existe a dublagem.", lista([("nao", "Sem legenda")] + Janela.linguas, Janela.pref("legenda").isEmpty ? "nao" : Janela.pref("legenda")) { d.mudarPref("legenda", $0) }),
      linha("Pular patrocínio", "Trechos marcados pela comunidade do SponsorBlock.", chave(Janela.pulaPatrocinio) { d.mudarPatrocinio($0) }),
      linha("Vídeo flutuante sozinho", "Quando outra janela cobre o Unfeed por inteiro.", chave(d.pipAoSair) { if $0 != d.pipAoSair { d.alternarPiPAoSair() } }),
    ])
    let zoom = Int((d.web.pageZoom * 100).rounded())
    let tamanhos = Set([80, 90, 100, 110, 120, 130, 150, zoom]).sorted().map { (String($0), "\($0)%") }
    grupo("Aparência", [
      linha("Idioma", nil, lista([("auto", tr("Automático (do Mac)"))] + Idioma.allCases.map { ($0.rawValue, $0.nome) }, escolhaDeIdioma, traduz: false) {
        let i = NSMenuItem(); i.representedObject = $0; d.escolherIdioma(i)
        DispatchQueue.main.async { d.ajustesJanela?.montar(); d.guiaJanela?.close(); d.guiaJanela = nil }
      }),
      linha("Abas do topo", nil, lista([("icone", "Só ícone"), ("ambos", "Ícone e texto"), ("texto", "Só texto")], d.estiloDasAbas) {
        guardado.set($0, forKey: "abasEstilo"); d.montarAbas()
      }),
      linha("Tamanho da interface", nil, lista(tamanhos, String(zoom)) { d.mudarZoom((Double($0) ?? 100) / 100) }),
    ])
    grupo("Desempenho", [
      linha("Pré-carregar abas", "Abrem na hora, mas cada uma usa de 400 a 650 MB de memória.",
            lista([("desligado", "Desligado"), ("principais", "Só as principais"), ("todas", "Todas")], d.modoPre) {
              let i = NSMenuItem(); i.representedObject = $0; d.escolherPre(i)
            }),
    ])
    grupo("Seus dados", [
      linha("Exportar", "Ajustes, grupos, fila, atalhos e vistos num arquivo. A conta não vai junto.", botao("Exportar…") { d.exportarAjustes() }),
      linha("Importar", "Troca os deste Mac pelos do arquivo.", botao("Importar…") { d.importarAjustes() }),
    ])
    // the list is taller than a laptop screen: the window stops at screen height and the rest scrolls
    pilha.translatesAutoresizingMaskIntoConstraints = false
    pilha.widthAnchor.constraint(equalToConstant: Ajustes.largura).isActive = true
    let fundo = Guia.FundoVirado(), rolagem = NSScrollView()
    fundo.translatesAutoresizingMaskIntoConstraints = false
    fundo.addSubview(pilha)
    rolagem.drawsBackground = false
    rolagem.hasVerticalScroller = true
    let onde = (w.contentView as? NSScrollView)?.contentView.bounds.origin
    rolagem.documentView = fundo
    w.contentView = rolagem
    NSLayoutConstraint.activate([
      fundo.topAnchor.constraint(equalTo: rolagem.contentView.topAnchor), fundo.leadingAnchor.constraint(equalTo: rolagem.contentView.leadingAnchor),
      fundo.widthAnchor.constraint(equalToConstant: Ajustes.largura),
      pilha.topAnchor.constraint(equalTo: fundo.topAnchor), pilha.bottomAnchor.constraint(equalTo: fundo.bottomAnchor), pilha.leadingAnchor.constraint(equalTo: fundo.leadingAnchor),
    ])
    fundo.layoutSubtreeIfNeeded()
    let tela = (w.isVisible ? w.screen : dono?.window?.screen) ?? NSScreen.main
    let cabe = (tela?.visibleFrame.height ?? 800) - 80
    w.setContentSize(NSSize(width: Ajustes.largura, height: min(pilha.fittingSize.height, cabe)))
    if let o = onde { rolagem.contentView.scroll(to: o); rolagem.reflectScrolledClipView(rolagem.contentView) }   // changing the language rebuilds everything: stays where it was
  }
}
final class BotaoComAcao: NSButton {
  var aoClicar: (() -> Void)?
  @objc func clicou() { aoClicar?() }
}
final class CampoComAcao: NSTextField, NSTextFieldDelegate {
  var aoMudar: ((String) -> Void)?
  private var espera: DispatchWorkItem?
  // applies while the user types, with a short pause to avoid hiding mid-word
  func controlTextDidChange(_ n: Notification) {
    espera?.cancel()
    let t = DispatchWorkItem { [weak self] in if let s = self { s.aoMudar?(s.stringValue) } }
    espera = t; DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: t)
  }
  func controlTextDidEndEditing(_ n: Notification) { espera?.cancel(); aoMudar?(stringValue) }
}
final class ChaveComAcao: NSSwitch {
  var aoMudar: ((Bool) -> Void)?
  override init(frame: NSRect) { super.init(frame: frame); target = self; action = #selector(mudou) }
  required init?(coder: NSCoder) { fatalError() }
  @objc func mudou() { aoMudar?(state == .on) }
}
final class PopUpComAcao: NSPopUpButton {
  var aoMudar: ((NSPopUpButton) -> Void)?
  override init(frame: NSRect, pullsDown: Bool) {
    super.init(frame: frame, pullsDown: pullsDown)
    target = self; action = #selector(mudou)
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc func mudou() { aoMudar?(self) }
}

extension Janela {
  @objc func abrirAjustes() {
    // rebuilds on each open: size and recommendations also change via shortcut and menu
    if ajustesJanela == nil { ajustesJanela = Ajustes(dono: self) } else if ajustesJanela?.window?.isVisible == false { ajustesJanela?.montar() }
    ajustesJanela?.window?.center()
    ajustesJanela?.showWindow(nil)
    ajustesJanela?.window?.makeKeyAndOrderFront(nil)
  }
  func mudarOpcao(_ chave: String, _ valor: Bool, attr: String) {
    UserDefaults.standard.set(valor, forKey: chave)
    atualizarScripts(claro: claro)
    let ligado = chave == "comShorts" ? valor : valor
    for v in todasPaginas { v.evaluateJavaScript("window.telaOpcao && window.telaOpcao('\(attr)', \(ligado))") }
  }
}

//videos already seen in the player in this session, to go back and forward
enum Troca { static var antes: [String] = [], depois: [String] = [], atual: String?, pedido: String? }
