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
        esperarPronto(x, e.version ?? "", minha)
        fim(true)
      } catch {
        guard minha == vez else { return }
        NSLog("unfeed: uBlock Origin Lite falhou: \(error)"); contexto = nil; fim(false) }
    }
  }
  /// Test copies only: runs code inside uBlock's own background page.
  static func porDentro(_ js: String, _ fim: @escaping (String) -> Void) {
    guard Janela.testando, #available(macOS 15.4, *), let x = contexto as? WKWebExtensionContext else { return fim("no context") }
    let erros = x.errors.map { "\($0.localizedDescription)" }.joined(separator: " | "), s = NSSelectorFromString("_backgroundWebView")
    guard x.responds(to: s), let v = x.value(forKey: "_backgroundWebView") as? WKWebView else { return fim("no background; errors: \(erros)") }
    v.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { r in fim("\(r); errors: \(erros)") }
  }
  // uBlock turns on one more list for each language of the Mac except English. While doing it, it asks macOS to save some rules,
  // and that request never gets an answer (seen on macOS 26.5): uBlock stops there, before registering the part that takes the
  // ads out of the videos, at every launch. Those lists are for sites in each language, and here there is only YouTube:
  // the extra ones are turned off and uBlock starts again. Then, once per version, an empty page proves that it works,
  // and the pages opened before that load again.
  static var aoFicarPronto: (() -> Void)?
  private static var sonda: WKWebView?
  @available(macOS 15.4, *)
  private static func esperarPronto(_ x: WKWebExtensionContext, _ versao: String, _ minha: Int) {
    Task { @MainActor in
      let inicio = Date()
      while minha == vez, Date().timeIntervalSince(inicio) < 600 {
        try? await x.loadBackgroundContent()   // macOS puts uBlock to sleep after 30 s without events, even halfway through
        switch await tirarListasExtras(x, versao) {
        case "again" where recomecos < 3:
          guard minha == vez else { return }
          recomecos += 1; descarregar(); carregar { _ in }; return
        case "ok":
          if UserDefaults.standard.string(forKey: "bloqueioPronto") == versao { sonda = nil; return }
          if await bloqueia() {
            guard minha == vez else { return }
            UserDefaults.standard.set(versao, forKey: "bloqueioPronto")
            NSLog("unfeed: uBlock Origin Lite ready"); sonda = nil; aoFicarPronto?(); return
          }
        default: break
        }
        try? await Task.sleep(nanoseconds: 2_000_000_000)
      }
      if minha == vez { sonda = nil; NSLog("unfeed: uBlock Origin Lite did not get ready") }
    }
  }
  private static var recomecos = 0
  /// Runs in a page of uBlock itself, the only place that can reach its settings. "ok", "again" (a list was turned off: uBlock
  /// has to start over) or "wait" (uBlock did not write its settings yet).
  @available(macOS 15.4, *) @MainActor
  private static func tirarListasExtras(_ x: WKWebExtensionContext, _ versao: String) async -> String {
    guard let cfg = x.webViewConfiguration else { return "wait" }
    let v = WKWebView(frame: .zero, configuration: cfg)
    v.load(URLRequest(url: x.baseURL.appendingPathComponent("web_accessible_resources/noop.html")))
    for _ in 0..<40 where v.isLoading || v.url == nil { try? await Task.sleep(nanoseconds: 50_000_000) }
    let r = try? await v.callAsyncJavaScript("""
      const { rulesetConfig: c } = await browser.storage.local.get('rulesetConfig');
      if (!c || c.version !== versao) return 'wait';
      const nossas = browser.runtime.getManifest().declarative_net_request.rule_resources.filter(r => r.enabled).map(r => r.id);
      const extras = c.enabledRulesets.filter(i => !nossas.includes(i));
      if (!extras.length) return 'ok';
      c.enabledRulesets = c.enabledRulesets.filter(i => nossas.includes(i));
      await browser.storage.local.set({ rulesetConfig: c });
      await Promise.race([browser.declarativeNetRequest.updateEnabledRulesets({ disableRulesetIds: extras, enableRulesetIds: [] }).catch(() => 0),
                          new Promise(r => setTimeout(r, 4000))]);
      return 'again';
      """, arguments: ["versao": versao], in: nil, contentWorld: .page)
    return r as? String ?? "wait"
  }
  static let marca = "(()=>{const d=Object.getOwnPropertyDescriptor(window,'ytInitialPlayerResponse');return !!(d&&(d.get||d.set))})()"
  /// An empty page with YouTube's address, never sent to the network: uBlock leaves its mark there when it is working.
  @available(macOS 15.4, *) @MainActor
  private static func bloqueia() async -> Bool {
    if sonda == nil {
      let cfg = WKWebViewConfiguration()
      cfg.webExtensionController = controle as? WKWebExtensionController
      sonda = WKWebView(frame: .zero, configuration: cfg)
    }
    guard let v = sonda else { return false }
    v.loadHTMLString("<!doctype html><title></title>", baseURL: URL(string: "https://www.youtube.com/")!)
    try? await Task.sleep(nanoseconds: 1_500_000_000)
    return (try? await v.evaluateJavaScript(marca)) as? Bool ?? false
  }
  static func descarregar() {
    vez += 1
    guard #available(macOS 15.4, *), let c = controle as? WKWebExtensionController, let x = contexto as? WKWebExtensionContext else { return }
    try? c.unload(x); contexto = nil
  }
}

extension Janela {
  /// uBlock got ready with pages already open: the ones on YouTube without it load again, the video at the same second.
  /// Other pages (signing in to Google) and music that is playing are left alone.
  func recarregarSemBloqueio() {
    let js = """
      (()=>{if(!/(^|\\.)youtube\\.com$/.test(location.hostname)||\(Bloqueio.marca))return false;
      const p=document.getElementById('movie_player'),u=new URL(location.href);
      if(u.hostname==='music.youtube.com'&&[...document.querySelectorAll('video')].some(v=>!v.paused))return false;
      if(u.pathname==='/watch'){const t=p&&p.getCurrentTime?Math.floor(p.getCurrentTime()):0;if(t>3)u.searchParams.set('t',t+'s');location.replace(u.href)}
      else location.reload();return true})()
      """
    trocarReserva()
    for v in Set(Array(paginas.values) + [player].compactMap { $0 }) { v.evaluateJavaScript(js) }
  }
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
