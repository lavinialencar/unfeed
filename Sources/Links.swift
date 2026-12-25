// YouTube links clicked in other apps open here.
// macOS does not let an app handle just one site: either it is the default browser, or it receives nothing. So, with the switch
// turned on in Settings, Unfeed receives every link, keeps the YouTube ones, and passes the rest to the previous browser.
// The address unfeed://watch?v=ID (or unfeed://open?url=...) always works, for Mac Shortcuts and other programs.
import AppKit

enum Links {
  enum Destino: Equatable { case video(String), pagina(String), musica(URL), fora(URL), nada }

  static func destino(_ u: URL) -> Destino {
    switch u.scheme?.lowercased() {
    case "http", "https": return daWeb(u)
    case "unfeed":
      let itens = URLComponents(url: u, resolvingAgainstBaseURL: false)?.queryItems ?? []
      var alvo: URL?
      if u.host?.lowercased() == "open" { alvo = itens.first { $0.name == "url" }?.value.flatMap(URL.init(string:)) }
      else if let c = URLComponents(string: SITE + "/" + (u.host ?? "") + u.path + (u.query.map { "?" + $0 } ?? "")) { alvo = c.url }
      // any site can call unfeed://, so only YouTube enters through here; the rest opens nothing
      guard let a = alvo, ["http", "https"].contains(a.scheme?.lowercased() ?? "") else { return .nada }
      let d = daWeb(a); if case .fora = d { return .nada }
      return d
    default: return .nada
    }
  }
  private static func daWeb(_ u: URL) -> Destino {
    guard var h = u.host?.lowercased(), let c = URLComponents(url: u, resolvingAgainstBaseURL: false) else { return .fora(u) }
    for p in ["www.", "m."] where h.hasPrefix(p) { h = String(h.dropFirst(p.count)) }
    let partes = u.path.split(separator: "/").map(String.init), itens = c.queryItems ?? []
    let video = { (id: String) -> Destino in
      guard idDeVideoValido(id) else { return .fora(u) }
      var n = URLComponents(); n.path = "/watch"
      n.queryItems = [URLQueryItem(name: "v", value: id)] + itens.filter { ["list", "index", "t"].contains($0.name) }
      if !itens.contains(where: { $0.name == "t" }), let s = itens.first(where: { $0.name == "start" })?.value { n.queryItems?.append(URLQueryItem(name: "t", value: s)) }
      return n.string.map { .video($0) } ?? .fora(u)
    }
    switch h {
    case "youtu.be": return video(partes.first ?? "")
    case "music.youtube.com": var s = c; s.scheme = "https"; return .musica(s.url ?? u)
    case "youtube.com", "youtube-nocookie.com":
      let primeira = partes.first ?? ""
      if primeira == "watch" { return video(itens.first { $0.name == "v" }?.value ?? "") }
      if ["shorts", "live", "embed", "v"].contains(primeira), partes.count > 1 { return video(partes[1]) }
      // view-only pages: signing out, purchasing, and similar stay in the browser
      guard primeira.isEmpty || primeira.hasPrefix("@") || ["channel", "c", "user", "playlist", "feed", "results", "hashtag", "post"].contains(primeira) else { return .fora(u) }
      return .pagina((c.percentEncodedPath.isEmpty ? "/" : c.percentEncodedPath) + (c.percentEncodedQuery.map { "?" + $0 } ?? ""))
    default: return .fora(u)
    }
  }

  // ---------- default browser ----------
  private static let web = URL(string: "https://example.com")!
  private static func eu(_ app: URL?) -> Bool { app.flatMap { Bundle(url: $0)?.bundleIdentifier } == Bundle.main.bundleIdentifier }
  static var ligado: Bool { eu(NSWorkspace.shared.urlForApplication(toOpen: web)) }
  // the browser that receives the rest: the previous default; if gone, Safari; never Unfeed itself
  static var navegador: URL? {
    let atual = NSWorkspace.shared.urlForApplication(toOpen: web)
    if let a = atual, !eu(a) { return a }
    let guardado = UserDefaults.standard.string(forKey: "navegadorDeFora").flatMap { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) }
    return [guardado, NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Safari")].compactMap { $0 }.first { !eu($0) }
      ?? NSWorkspace.shared.urlsForApplications(toOpen: web).first { !eu($0) }
  }
  static func mudar(_ ligar: Bool, _ pronto: @escaping (Bool) -> Void) {
    guard !Janela.testando else { pronto(false); return }
    guard let fora = navegador else { pronto(false); return }
    if ligar { UserDefaults.standard.set(Bundle(url: fora)?.bundleIdentifier, forKey: "navegadorDeFora") }
    let app = ligar ? Bundle.main.bundleURL : fora
    // Mac shows its own confirmation prompt; if the answer is no, returns an error
    NSWorkspace.shared.setDefaultApplication(at: app, toOpenURLsWithScheme: "http") { e in
      guard e == nil else { DispatchQueue.main.async { pronto(false) }; return }
      NSWorkspace.shared.setDefaultApplication(at: app, toOpenURLsWithScheme: "https") { e in DispatchQueue.main.async { pronto(e == nil) } }
    }
  }
  static var abertosNoTeste: [String] = []
  static func abrirNoNavegador(_ us: [URL], _ pronto: (() -> Void)? = nil) {
    if Janela.testando {
      abertosNoTeste += us.map { $0.absoluteString }
      if let p = chaveDeTeste("YT_DEPURAR") { try? abertosNoTeste.joined(separator: "\n").write(toFile: p + "/fora.txt", atomically: true, encoding: .utf8) }
      pronto?(); return
    }
    guard !us.isEmpty, let n = navegador else { pronto?(); return }
    NSWorkspace.shared.open(us, withApplicationAt: n, configuration: NSWorkspace.OpenConfiguration()) { _, _ in DispatchQueue.main.async { pronto?() } }
  }
}

extension Janela {
  func abrirLinks(_ us: [URL]) {
    var fora: [URL] = [], dentro = false
    for u in us {
      switch Links.destino(u) {
      case .fora(let x): fora.append(x)
      case .nada: continue
      // multiple at once: the first plays, the others go to the queue
      case .video(let c):
        if dentro, let id = idDoVideo(URL(string: SITE + c)) { adicionarNaFila(["id": id]) } else { abrirVideo(c) }
        dentro = true
      case .pagina(let c): abrirNaAba(c); dentro = true
      case .musica(let x):
        if player != nil && web === player { encolherPlayer() }
        if abaAtual != ABA_MUSICA { navegarAba(ABA_MUSICA) }   // already there, this would go back to its home, over the link
        web.load(URLRequest(url: x)); dentro = true
      }
    }
    if !fora.isEmpty { Links.abrirNoNavegador(fora) }
    if dentro, !Janela.testando { showWindow(nil); if window?.isMiniaturized == true { window?.deminiaturize(nil) }; window?.makeKeyAndOrderFront(nil) }
  }
}
