// A page that could not be reached used to stay blank. This screen covers it, and goes away by itself when the page loads.
import AppKit
import Network
import WebKit

final class SemRede: NSView {
  private weak var dono: Janela?
  init(_ d: Janela) {
    dono = d
    super.init(frame: d.fundo.bounds)
    autoresizingMask = [.width, .height]; wantsLayer = true
    func texto(_ t: String, _ tamanho: CGFloat, _ peso: NSFont.Weight, _ cor: NSColor) -> NSTextField {
      let l = NSTextField(wrappingLabelWithString: tr(t)); l.alignment = .center; l.isSelectable = false
      l.font = .systemFont(ofSize: tamanho, weight: peso); l.textColor = cor; l.preferredMaxLayoutWidth = 380
      l.widthAnchor.constraint(lessThanOrEqualToConstant: 380).isActive = true
      return l
    }
    let p = NSStackView(views: [
      texto("Sem conexão com o YouTube", 24, .bold, .labelColor),
      texto("Confira sua internet. A página volta sozinha quando a conexão voltar.", 14, .regular, .secondaryLabelColor),
      BotaoCheio(tr("Tentar de novo")) { [weak d] in d?.tentarDeNovo() },
    ])
    p.orientation = .vertical; p.alignment = .centerX; p.spacing = 10
    p.setCustomSpacing(26, after: p.arrangedSubviews[1])
    p.translatesAutoresizingMaskIntoConstraints = false; addSubview(p)
    NSLayoutConstraint.activate([p.centerXAnchor.constraint(equalTo: centerXAnchor), p.centerYAnchor.constraint(equalTo: centerYAnchor),
                                 p.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, constant: -48)])
    pintar()
  }
  required init?(coder: NSCoder) { fatalError() }
  override func viewDidChangeEffectiveAppearance() { super.viewDidChangeEffectiveAppearance(); pintar() }
  func pintar() { layer?.backgroundColor = dono?.corDeFundo.cgColor }
  // nothing reaches the page underneath
  override func mouseDown(with e: NSEvent) {}
  override func rightMouseDown(with e: NSEvent) {}
  override func scrollWheel(with e: NSEvent) {}
}

extension Janela {
  /// Only what a missing connection causes. A cancelled load (external link, Shorts, a faster click) is not one.
  static let errosDeRede: Set<Int> = [NSURLErrorNotConnectedToInternet, NSURLErrorTimedOut, NSURLErrorCannotFindHost, NSURLErrorCannotConnectToHost,
                                      NSURLErrorNetworkConnectionLost, NSURLErrorDNSLookupFailed, NSURLErrorInternationalRoamingOff, NSURLErrorDataNotAllowed]

  func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError erro: Error) {
    let e = erro as NSError
    if Janela.testando { ultimoErroDeRede = "\(e.domain):\(e.code)" }
    guard e.domain == NSURLErrorDomain, Janela.errosDeRede.contains(e.code) else { return }
    if w === reserva { largarReserva(); return }
    let pedido = (e.userInfo[NSURLErrorFailingURLErrorKey] as? URL) ?? paginas.first { $0.value === w }.map { enderecoDaAba($0.key) }
    faltouRede(w, pedido)
  }
  func faltouRede(_ w: WKWebView, _ pedido: URL?) {
    guard w !== reserva else { return }
    semRede.setObject(pedido as NSURL?, forKey: w)
    if w !== web, w !== player { w.isHidden = true }   // a tab behind waits for its click
    if w === carregandoPre { proximaPre() }
    atualizarSemRede()
  }
  /// The screen follows the page in view: another tab may be fine.
  func atualizarSemRede() {
    if semRede.object(forKey: web) != nil || player.flatMap({ semRede.object(forKey: $0) }) != nil { vigiarRede() } else { largarVigiaDeRede() }
    guard semRede.object(forKey: web) != nil else {
      if let t = telaSemRede { telaSemRede = nil; t.removeFromSuperview() }
      return
    }
    let t = telaSemRede ?? SemRede(self)
    telaSemRede = t; t.frame = fundo.bounds; t.pintar()
    fundo.addSubview(t, positioned: .below, relativeTo: boasVindas ?? (moldura.superview != nil ? moldura : alca))
  }
  func carregarDeNovo(_ w: WKWebView) {
    guard let u = semRede.object(forKey: w) as URL?, !w.isLoading else { return }
    w.isHidden = false; w.load(URLRequest(url: u))
  }
  func tentarDeNovo() {
    carregarDeNovo(web)
    if let p = player, p !== web { carregarDeNovo(p) }
  }
  /// Tries when the connection is back and, for a Wi-Fi that is on without internet, every 20 s while the screen shows.
  private func vigiarRede() {
    guard vigiaDeRede == nil else { return }
    let v = NWPathMonitor(); vigiaDeRede = v
    var antes: NWPath.Status?
    v.pathUpdateHandler = { [weak self] p in
      let voltou = antes != nil && antes != .satisfied && p.status == .satisfied
      antes = p.status
      if voltou { self?.tentarDeNovo() }
    }
    v.start(queue: .main)
    relogioDeRede = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in self?.tentarDeNovo() }
  }
  private func largarVigiaDeRede() {
    vigiaDeRede?.cancel(); vigiaDeRede = nil; relogioDeRede?.invalidate(); relogioDeRede = nil
  }
  /// The page answered: the screen goes.
  func redeVoltou(_ w: WKWebView) {
    guard semRede.object(forKey: w) != nil else { return }
    semRede.removeObject(forKey: w); atualizarSemRede()
    if player == nil { adiantarPlayer() }
  }
}
