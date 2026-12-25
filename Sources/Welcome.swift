// First open: three short screens over the window (what it is, what to show, the account). Settings brings them back.
import AppKit

final class BotaoCheio: NSButton {   // the one button that matters on the screen
  var aoClicar: (() -> Void)?
  private let nome: String
  init(_ t: String, _ acao: @escaping () -> Void) {
    nome = t; aoClicar = acao
    super.init(frame: .zero)
    title = t; isBordered = false; wantsLayer = true; font = .systemFont(ofSize: 15, weight: .semibold)
    target = self; action = #selector(clicou); keyEquivalent = "\r"
    heightAnchor.constraint(equalToConstant: 44).isActive = true
    widthAnchor.constraint(equalToConstant: max(240, (t as NSString).size(withAttributes: [.font: font!]).width + 56)).isActive = true
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc private func clicou() { aoClicar?() }
  override var wantsUpdateLayer: Bool { false }
  override func draw(_ r: NSRect) {
    let escuro = effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
    (escuro ? NSColor(white: isHighlighted ? 0.8 : 0.96, alpha: 1) : NSColor(white: isHighlighted ? 0.25 : 0.06, alpha: 1)).setFill()
    NSBezierPath(roundedRect: bounds, xRadius: 22, yRadius: 22).fill()
    let a = NSAttributedString(string: nome, attributes: [.font: font!, .foregroundColor: escuro ? NSColor.black : NSColor.white]), s = a.size()
    a.draw(at: NSPoint(x: (bounds.width - s.width) / 2, y: (bounds.height - s.height) / 2))
  }
  override func drawFocusRingMask() { NSBezierPath(roundedRect: bounds, xRadius: 22, yRadius: 22).fill() }
  override var focusRingMaskBounds: NSRect { bounds }
}

final class BoasVindas: NSView {
  weak var dono: Janela?
  private(set) var passo = 0
  private var tela: NSView?
  private let pontos = NSStackView()
  init(_ d: Janela) {
    dono = d
    super.init(frame: d.fundo.bounds)
    autoresizingMask = [.width, .height]; wantsLayer = true
    pontos.spacing = 8; pontos.translatesAutoresizingMaskIntoConstraints = false; addSubview(pontos)
    for _ in 0..<3 { let p = NSView(); p.wantsLayer = true; p.layer?.cornerRadius = 3; pontos.addArrangedSubview(p); p.widthAnchor.constraint(equalToConstant: 6).isActive = true; p.heightAnchor.constraint(equalToConstant: 6).isActive = true }
    pontos.setAccessibilityElement(false)
    NSLayoutConstraint.activate([pontos.centerXAnchor.constraint(equalTo: centerXAnchor), pontos.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -28)])
    ir(0)
  }
  required init?(coder: NSCoder) { fatalError() }
  override var acceptsFirstResponder: Bool { true }
  override func viewDidChangeEffectiveAppearance() { super.viewDidChangeEffectiveAppearance(); pintar() }
  // nothing reaches the page underneath
  override func mouseDown(with e: NSEvent) {}
  override func rightMouseDown(with e: NSEvent) {}
  override func scrollWheel(with e: NSEvent) {}
  override func cancelOperation(_ s: Any?) { if passo > 0 { ir(passo - 1) } }
  private func pintar() {
    layer?.backgroundColor = dono?.corDeFundo.cgColor
    let escuro = effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
    for (i, p) in pontos.arrangedSubviews.enumerated() { p.layer?.backgroundColor = NSColor(white: escuro ? 1 : 0, alpha: i == passo ? 0.9 : 0.25).cgColor }
  }
  func ir(_ n: Int) {
    let volta = n < passo, antiga = tela
    passo = n; pintar()
    let nova = montar(n)
    nova.translatesAutoresizingMaskIntoConstraints = false; nova.wantsLayer = true; nova.alphaValue = 0
    addSubview(nova); tela = nova
    let meio = nova.centerXAnchor.constraint(equalTo: centerXAnchor)
    NSLayoutConstraint.activate([meio, nova.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -8)])
    layoutSubtreeIfNeeded(); window?.recalculateKeyViewLoop()
    let calmo = dono?.semMovimento ?? true, lado: CGFloat = volta ? -28 : 28
    if !calmo, antiga != nil { nova.layer?.transform = CATransform3DMakeTranslation(lado, 0, 0) }
    antiga?.setAccessibilityHidden(true)
    NSAnimationContext.runAnimationGroup({ c in
      c.duration = calmo ? 0.01 : 0.16; antiga?.animator().alphaValue = 0
    }) { antiga?.removeFromSuperview() }
    DispatchQueue.main.asyncAfter(deadline: .now() + (calmo || antiga == nil ? 0.05 : 0.12)) {
      NSAnimationContext.runAnimationGroup { c in
        c.duration = calmo ? 0.01 : 0.32; c.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 0.8, 0.2, 1); c.allowsImplicitAnimation = true
        nova.animator().alphaValue = 1; nova.layer?.transform = CATransform3DIdentity
      }
    }
  }
  private func texto(_ t: String, _ tamanho: CGFloat, _ peso: NSFont.Weight, _ cor: NSColor = .labelColor, largura: CGFloat = 520) -> NSTextField {
    let l = NSTextField(wrappingLabelWithString: tr(t))
    l.font = .systemFont(ofSize: tamanho, weight: peso); l.textColor = cor; l.alignment = .center; l.isSelectable = false
    l.preferredMaxLayoutWidth = largura; l.widthAnchor.constraint(lessThanOrEqualToConstant: largura).isActive = true
    return l
  }
  private func leve(_ t: String, _ acao: @escaping () -> Void) -> NSButton {
    let b = BotaoComAcao(title: tr(t), target: nil, action: nil)
    b.isBordered = false; b.font = .systemFont(ofSize: 13); b.contentTintColor = .secondaryLabelColor
    b.aoClicar = acao; b.target = b; b.action = #selector(BotaoComAcao.clicou); b.heightAnchor.constraint(equalToConstant: 28).isActive = true
    return b
  }
  private func chave(_ ligado: Bool, _ acao: @escaping (Bool) -> Void) -> NSView {
    let b = ChaveComAcao(); b.controlSize = .small; b.state = ligado ? .on : .off; b.aoMudar = acao; return b
  }
  private func montar(_ n: Int) -> NSView {
    let p = NSStackView(); p.orientation = .vertical; p.alignment = .centerX; p.spacing = 12
    func por(_ v: NSView, _ depois: CGFloat) { p.addArrangedSubview(v); p.setCustomSpacing(depois, after: v) }
    guard let d = dono else { return p }
    switch n {
    case 0:
      let i = NSImageView(image: NSApp.applicationIconImage); i.imageScaling = .scaleProportionallyUpOrDown; i.setAccessibilityElement(false)
      i.widthAnchor.constraint(equalToConstant: 152).isActive = true; i.heightAnchor.constraint(equalToConstant: 152).isActive = true
      por(i, 20); por(texto("YouTube, sem o barulho.", 52, .bold, largura: 780), 12)
      por(texto("Você abre o vídeo e vê o vídeo.", 18, .regular, .secondaryLabelColor), 32)
      por(BotaoCheio(tr("Começar")) { [weak self] in self?.ir(1) }, 0)
    case 1:
      por(texto("O que você quer ver?", 36, .bold, largura: 700), 8)
      por(texto("Dá pra mudar depois, nos Ajustes.", 14, .regular, .secondaryLabelColor), 24)
      let g = UserDefaults.standard
      por(Ajustes.cartao((Bloqueio.existe ? [Ajustes.linha("Bloquear anúncios", nil, chave(Bloqueio.ligado) { [weak d] in d?.mudarBloqueio($0) })] : []) + [
        Ajustes.linha("Mostrar Shorts", "Abrem como vídeo normal.", chave(g.bool(forKey: "comShorts")) { [weak d] in d?.mudarOpcao("comShorts", $0, attr: "tela-com-shorts") }),
        Ajustes.linha("Comentários", nil, chave(!g.bool(forKey: "semComentarios")) { [weak d] in d?.mudarOpcao("semComentarios", !$0, attr: "tela-sem-comentarios") }),
        Ajustes.linha("Recomendações ao lado do vídeo", nil, chave(!d.semRecomendacoes) { [weak d] quer in if let d = d, quer == d.semRecomendacoes { d.alternarRecomendacoes() } }),
        Ajustes.linha("Esconder vídeos já vistos", "A partir de 90% assistido.", chave(Janela.filtroLigado("vistos")) { [weak d] in d?.mudarFiltro("vistos", $0) }),
      ]), 28)
      por(BotaoCheio(tr("Continuar")) { [weak self] in self?.ir(2) }, 8)
      por(leve("Voltar") { [weak self] in self?.ir(0) }, 0)
    default:
      let dentro = UserDefaults.standard.data(forKey: "fotoConta").flatMap(NSImage.init(data:))
      let i = NSImageView(image: dentro.map { Janela.redonda($0, lado: 104) } ?? NSApp.applicationIconImage); i.imageScaling = .scaleProportionallyUpOrDown; i.setAccessibilityElement(false)
      i.widthAnchor.constraint(equalToConstant: 104).isActive = true; i.heightAnchor.constraint(equalToConstant: 104).isActive = true
      por(i, 20)
      if dentro != nil {
        por(texto("Sua conta já está aqui.", 36, .bold, largura: 700), 32)
        por(BotaoCheio(tr("Abrir o Unfeed")) { [weak d] in d?.fecharBoasVindas(entrar: false) }, 8)
        por(leve("Voltar") { [weak self] in self?.ir(1) }, 0)
      } else {
        por(texto("Entre pra ver seus canais", 36, .bold, largura: 700), 8)
        por(texto("Suas inscrições, playlists e histórico aparecem no Unfeed.", 15, .regular, .secondaryLabelColor), 32)
        por(BotaoCheio(tr("Entrar com o Google")) { [weak d] in d?.fecharBoasVindas(entrar: true) }, 8)
        por(leve("Usar sem conta") { [weak d] in d?.fecharBoasVindas(entrar: false) }, 20)
        por(texto("Você digita a senha na página do Google. O Unfeed não lê nem guarda.", 12, .regular, .secondaryLabelColor), 0)
      }
    }
    return p
  }
}

extension Janela {
  // a new install, or one that quit halfway through
  static func devemAparecer(janelaNova: Bool) -> Bool {
    let u = UserDefaults.standard
    if janelaNova, u.string(forKey: "boasVindas") == nil { u.set("falta", forKey: "boasVindas") }
    return u.string(forKey: "boasVindas") == "falta"
  }
  @objc func abrirBoasVindas() {
    guard boasVindas == nil, let w = window else { return }
    if cinema { sairCinema() }
    if abaAtual == ABA_MUSICA { abrir(SITE + "/") }
    todasPaginas.forEach(pausarVideos)   // nothing plays behind it
    let v = BoasVindas(self)
    fundo.addSubview(v, positioned: .below, relativeTo: alca)
    boasVindas = v; w.toolbar?.isVisible = false; v.frame = fundo.bounds
    w.makeFirstResponder(v)
  }
  func fecharBoasVindas(entrar quer: Bool) {
    guard let v = boasVindas else { return }
    boasVindas = nil; UserDefaults.standard.set("vista", forKey: "boasVindas")
    window?.toolbar?.isVisible = true; posicionarAlca(); avisarAlturaDaBarra(forcar: true)
    if quer { entrar() }
    NSAnimationContext.runAnimationGroup({ $0.duration = semMovimento ? 0.01 : 0.3; v.animator().alphaValue = 0 }) { v.removeFromSuperview() }
    window?.makeFirstResponder(web)
  }
}
