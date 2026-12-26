// Ad blocking: loads the official uBlock Origin Lite for Safari, unmodified, from Resources/ublock (see ublock.sh).
// Apple lets apps load extensions since macOS 15.4. Before that the switch is not shown in Settings.
import WebKit

enum Bloqueio {
  private static var controle: Any?
  private static var contexto: Any?
  private static var vez = 0   // switched off (or on again) while loading: the older load gives up
  static var carregado: Bool { contexto != nil }
  private static let esquema = "safari-web-extension"
  static let pasta: URL? = {
    guard #available(macOS 15.4, *), let u = Bundle.main.resourceURL?.appendingPathComponent("ublock", isDirectory: true),
          FileManager.default.fileExists(atPath: u.appendingPathComponent("manifest.json").path) else { return nil }
    return URL(fileURLWithPath: u.path, isDirectory: true)   // must be absolute: WebKit stops the app on a relative URL
  }()
  static var existe: Bool { pasta != nil }
  static var ligado: Bool { existe && !UserDefaults.standard.bool(forKey: "semBloqueio") }

  static func entrar(_ cfg: WKWebViewConfiguration) {
    guard existe, #available(macOS 15.4, *) else { return }
    if controle == nil {
      WKWebExtension.MatchPattern.registerCustomURLScheme(esquema)
      let c = WKWebExtensionController(configuration: .init(identifier: UUID(uuidString: "5B0F6B0A-1111-4A7E-9C55-0C1D5A2B3C4D")!))
      controle = c
      // the first page waits for the extension (about 0.1 s), at most 1.5 s
      if ligado {
        var pronto = false
        carregar { _ in pronto = true }
        let limite = Date().addingTimeInterval(1.5)
        while !pronto && Date() < limite { RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.01)) }
      }
    }
    cfg.webExtensionController = controle as? WKWebExtensionController
  }

  static func carregar(_ fim: @escaping (Bool) -> Void) {
    guard #available(macOS 15.4, *), let p = pasta, let c = controle as? WKWebExtensionController else { return fim(false) }
    if contexto != nil { return fim(true) }
    vez += 1; let minha = vez
    Task { @MainActor in
      do {
        let e = try await WKWebExtension(resourceBaseURL: p)
        guard minha == vez else { return }
        let x = WKWebExtensionContext(for: e)
        x.uniqueIdentifier = "ublock"   // fixed, so its settings survive between launches
        // The address of its pages in Safari, always the same. With the default one (random, another scheme) uBlock does not
        // know it is in WebKit, adds rules that carry the address, and macOS compiles the 120,000 rules again at every launch:
        // about 25 s of a whole core, twice
        x.baseURL = URL(string: "\(esquema)://5b0f6b0a-1111-4a7e-9c55-0c1d5a2b3c4e/")!
        for q in e.requestedPermissions { x.setPermissionStatus(.grantedExplicitly, for: q) }
        for q in e.allRequestedMatchPatterns.union(e.optionalPermissionMatchPatterns) { x.setPermissionStatus(.grantedExplicitly, for: q) }
        contexto = x
        try c.load(x)
        try await x.loadBackgroundContent()
        guard minha == vez else { return }
        NSLog("unfeed: uBlock Origin Lite \(e.version ?? "") ligado")
        fim(true)
      } catch {
        guard minha == vez else { return }
        NSLog("unfeed: uBlock Origin Lite falhou: \(error)"); contexto = nil; fim(false) }
    }
  }
  static func descarregar() {
    vez += 1
    guard #available(macOS 15.4, *), let c = controle as? WKWebExtensionController, let x = contexto as? WKWebExtensionContext else { return }
    try? c.unload(x); contexto = nil
  }
}

extension Janela {
  func mudarBloqueio(_ quer: Bool) {
    UserDefaults.standard.set(!quer, forKey: "semBloqueio")
    let recarregarTudo = { [weak self] in
      guard let self = self else { return }
      self.recarregarAbas()
      self.trocarReserva()
      // the video page goes back to the same second
      self.player?.evaluateJavaScript("(()=>{const p=document.getElementById('movie_player'),u=new URL(location.href);const t=p&&p.getCurrentTime?Math.floor(p.getCurrentTime()):0;if(t>3)u.searchParams.set('t',t+'s');location.replace(u.href)})()")
    }
    if quer { Bloqueio.carregar { [weak self] ok in
      if ok { recarregarTudo() }
      else { UserDefaults.standard.set(true, forKey: "semBloqueio"); self?.avisoCurto(tr("O bloqueio não ligou")); self?.ajustesJanela?.montar() }
    } } else { Bloqueio.descarregar(); recarregarTudo() }
  }
}
