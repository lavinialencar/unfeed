// New version notice and "report a problem". The app only asks GitHub which release is the latest, at most once a day.
// Nothing about the person or the Mac goes along, and nothing is installed by itself: Updater.swift does it when the person clicks.
import AppKit
import WebKit

enum Versao {
  static let pagina = "https://github.com/lavinialencar/unfeed"
  static var deTeste: String?   // test copies only: pretends to be another version
  static var daqui: String { deTeste ?? Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0" }
  static var avisa: Bool { !UserDefaults.standard.bool(forKey: "semAvisoVersao") }

  private static func numeros(_ v: String) -> [Int]? {
    let p = v.split(separator: ".", omittingEmptySubsequences: false).map { Int($0) }
    return p.isEmpty || p.count > 4 || p.contains(where: { $0 == nil || $0! < 0 }) ? nil : p.map { $0! }
  }
  /// By number, so 1.10 comes after 1.9. Anything that is not a version is never newer.
  static func maisNova(_ a: String, que b: String) -> Bool {
    guard let x = numeros(a), let y = numeros(b) else { return false }
    for i in 0..<max(x.count, y.count) {
      let m = i < x.count ? x[i] : 0, n = i < y.count ? y[i] : 0
      if m != n { return m > n }
    }
    return false
  }
  /// "1.7.0" out of ".../releases/tag/v1.7.0"
  static func doEndereco(_ u: URL?) -> String? {
    guard let u = u, u.host == "github.com", u.path.contains("/releases/tag/v") else { return nil }
    let v = String(u.lastPathComponent.dropFirst())
    return numeros(v) == nil ? nil : v
  }
  /// The newer version found by the last check, while this copy is still behind it.
  static var disponivel: String? {
    guard avisa, let v = UserDefaults.standard.string(forKey: "versaoNova"), maisNova(v, que: daqui) else { return nil }
    return v
  }
  static func procurar(_ fim: @escaping (Bool) -> Void) {
    let c = URLSessionConfiguration.ephemeral
    c.httpAdditionalHeaders = ["User-Agent": "Unfeed"]; c.timeoutIntervalForRequest = 20
    var r = URLRequest(url: URL(string: pagina + "/releases/latest")!)
    r.httpMethod = "HEAD"   // GitHub answers by redirecting to the page of the latest release
    let s = URLSession(configuration: c)
    s.dataTask(with: r) { _, resposta, _ in
      let v = doEndereco(resposta?.url)
      DispatchQueue.main.async {
        if let v = v {
          UserDefaults.standard.set(v, forKey: "versaoNova")
          UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "versaoVista")
        }
        fim(v != nil)
      }
    }.resume()
    s.finishTasksAndInvalidate()
  }

  static var enderecoDaNova: URL { URL(string: pagina + (disponivel.map { "/releases/tag/v" + $0 } ?? "/releases/latest"))! }
  /// The bug form on GitHub, with the two technical fields filled in.
  static var enderecoDoProblema: URL {
    let s = ProcessInfo.processInfo.operatingSystemVersion
    var chip = 0, t = MemoryLayout<Int>.size
    let apple = sysctlbyname("hw.optional.arm64", &chip, &t, nil, 0) == 0 && chip & 1 == 1
    var c = URLComponents(string: pagina + "/issues/new")!
    c.queryItems = [URLQueryItem(name: "template", value: "bug.yml"), URLQueryItem(name: "version", value: daqui),
                    URLQueryItem(name: "macos", value: "\(s.majorVersion).\(s.minorVersion).\(s.patchVersion) (\(apple ? "Apple silicon" : "Intel"))")]
    return c.url!
  }
}

extension Janela {
  /// At launch and whenever the app comes to the front: the app stays open for days.
  func verVersao() {
    guard Versao.avisa, !Janela.testando || Versao.deTeste != nil else { return }
    let ultima = UserDefaults.standard.double(forKey: "versaoVista"), agora = Date().timeIntervalSince1970
    if ultima <= agora, agora - ultima < 86_400 { avisarVersao(); return }
    let tentada = UserDefaults.standard.double(forKey: "versaoTentada")   // GitHub did not answer: waits an hour
    guard !vendoVersao, tentada > agora || agora - tentada > 3600 else { return }
    vendoVersao = true; UserDefaults.standard.set(agora, forKey: "versaoTentada")
    Versao.procurar { [weak self] _ in self?.vendoVersao = false; self?.avisarVersao() }
  }
  /// One short notice per version. After that it stays in Settings.
  func avisarVersao() {
    guard let v = Versao.disponivel, UserDefaults.standard.string(forKey: "versaoAvisada") != v,
          boasVindas == nil, prontaEm[ObjectIdentifier(web)] != nil, NSApp.isActive || Janela.testando else { return }
    let texto = String(format: tr("Saiu o Unfeed %@"), v)
    web.evaluateJavaScript("window.telaVersao ? window.telaVersao(\(textoJS(texto)), \(textoJS(tr("Atualizar o app")))) : false") { r, _ in
      if (r as? Bool) == true { UserDefaults.standard.set(v, forKey: "versaoAvisada") }
    }
  }
  func abrirVersaoNova() { Links.abrirNoNavegador([Versao.enderecoDaNova]) }
  func mudarAvisoVersao(_ liga: Bool) {
    UserDefaults.standard.set(!liga, forKey: "semAvisoVersao")
    if liga { verVersao() }
  }
}
