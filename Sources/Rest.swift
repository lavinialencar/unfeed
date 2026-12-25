import AppKit
import WebKit

/// Test switches only exist in a copy whose bundle id ends in ".teste". In the released app they do nothing.
func chaveDeTeste(_ nome: String) -> String? {
  guard Bundle.main.bundleIdentifier?.hasSuffix(".teste") == true else { return nil }
  return ProcessInfo.processInfo.environment[nome]
}

// Tabs out of view rest, so they stop costing processor and battery.
// A transparent page still counts as visible to WebKit: it kept drawing 30 to 60 times a second,
// seven YouTubes at once. Hidden for real, WebKit slows its timers and stops drawing it.
extension Janela {
  /// Normal, warning or critical: how short of memory the Mac is right now (1, 2 or 4).
  static var apertoDeMemoria: Int32 {
    if testando, let f = chaveDeTeste("YT_APERTO") { return Int32(f) ?? 1 }
    var n: Int32 = 1, t = MemoryLayout<Int32>.size
    return sysctlbyname("kern.memorystatus_vm_pressure_level", &n, &t, nil, 0) == 0 ? n : 1
  }

  /// Puts to rest, a moment later, every loaded tab that is not in front.
  func marcarDescanso(_ depois: Double = 1) {
    descanso?.cancel()
    let t = DispatchWorkItem { [weak self] in self?.descansarAbas() }
    descanso = t
    DispatchQueue.main.asyncAfter(deadline: .now() + depois, execute: t)
  }
  private func descansarAbas() {
    var falta = false, tocando = false
    for (c, v) in paginas where v !== web && v.alphaValue == 0 && !v.isHidden {
      // a page that just loaded gets 4 s awake to draw its thumbnails: opening it later is instant
      guard !v.isLoading, let q = prontaEm[ObjectIdentifier(v)], Date().timeIntervalSince(q) > 4 else { falta = true; continue }
      guard c == ABA_MUSICA else { v.isHidden = true; continue }
      // Music may be playing: it only rests in silence
      tocando = true
      v.evaluateJavaScript("[...document.querySelectorAll('video, audio')].some((m) => !m.paused)") { [weak self, weak v] r, _ in
        guard let self = self, let v = v, v !== self.web, v.alphaValue == 0, (r as? Bool) == false else { return }
        v.isHidden = true
      }
    }
    if falta { marcarDescanso(3) } else if tocando { marcarDescanso(20) }
  }

  /// The Mac is short of memory: lets go of tabs nobody opened in a while. They load again on click.
  func ligarAlivioDeMemoria() {
    if Janela.testando, chaveDeTeste("YT_APERTO") != nil { return }
    let f = DispatchSource.makeMemoryPressureSource(eventMask: [.warning, .critical], queue: .main)
    f.setEventHandler { [weak self, weak f] in self?.aliviarMemoria(critico: f?.data.contains(.critical) ?? false) }
    f.resume()
    alivio = f
  }
  func aliviarMemoria(critico: Bool) {
    if critico { largarReserva() }
    let limite: Double = critico ? 60 : 600
    // Music stays once opened: it may be playing. Home stays: it is where the app opens
    // the tab under a large video is still the current one
    for (c, v) in paginas where v !== web && c != abaAtual && c != ABA_INICIAL && !(c == ABA_MUSICA && vistaEm[c] != nil) {
      if Date().timeIntervalSince(vistaEm[c] ?? prontaEm[ObjectIdentifier(v)] ?? Date()) > limite { descartarPagina(c, v) }
    }
  }

  // ---------- the closed player waits, ready for the next video ----------
  // Throwing it away made the next video open YouTube from scratch, several seconds on the way.
  func guardarPlayer(_ p: WKWebView) {
    largarReserva()
    p.evaluateJavaScript("window.telaGuardar && window.telaGuardar(true)")
    p.setAllMediaPlaybackSuspended(true)   // a video still loading when it was closed must not start later, with no player to stop it
    reserva = p
  }
  /// Account or ad blocker changed: the waiting page is from before, so another one takes its place.
  func trocarReserva() { largarReserva(); adiantarPlayer() }
  func largarReserva() {
    guard let r = reserva else { return }
    reserva = nil
    olhos[ObjectIdentifier(r)] = nil
    r.navigationDelegate = nil; r.uiDelegate = nil
    r.stopLoading(); r.removeFromSuperview()
  }
  /// First video of the day: a player page waits in the background, if the Mac has memory to spare.
  func adiantarPlayer() {
    guard player == nil, reserva == nil, Janela.apertoDeMemoria < 4, !Janela.semAdiantar else { return }
    let p = novoPlayer()
    p.frame = fundo.bounds
    reserva = p
    p.load(URLRequest(url: URL(string: SITE + "/feed/you")!))
  }
  static let semAdiantar = chaveDeTeste("YT_SEM_ADIANTAR") != nil
}
