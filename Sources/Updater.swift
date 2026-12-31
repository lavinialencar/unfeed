// "Update" button: downloads the release from GitHub, checks it, swaps the app and opens it again. It only runs when the person clicks.
// If any check fails, the app stays as it was and the page of the release opens instead.
import AppKit
import CryptoKit

enum Atualizador {
  enum Falha: Error { case lugar, resposta, arquivo, soma, pacote, troca }
  static let idPublico = "io.github.lavinialencar.unfeed"
  private(set) static var andando = false

  // test copies read the release from a local folder
  private static var pastaDeTeste: URL? { chaveDeTeste("YT_ATUALIZAR").map { URL(fileURLWithPath: $0) } }

  static func atualizar(para v: String, _ fim: @escaping (Result<Void, Error>) -> Void) {
    guard !andando else { return }
    andando = true
    DispatchQueue.global(qos: .userInitiated).async {
      let r = Result { try fazer(v) }
      DispatchQueue.main.async { andando = false; fim(r) }
    }
  }

  /// An app opened straight from the downloads runs from a read-only place chosen by macOS, and has nothing to swap.
  static var lugarServe: Bool {
    let app = Bundle.main.bundleURL, fm = FileManager.default
    return app.pathExtension == "app" && !app.path.contains("/AppTranslocation/")
      && fm.isWritableFile(atPath: app.path) && fm.isWritableFile(atPath: app.appendingPathComponent("Contents").path)
  }

  private static func buscar(_ u: URL, limite: TimeInterval) throws -> URL {
    let c = URLSessionConfiguration.ephemeral
    c.httpAdditionalHeaders = ["User-Agent": "Unfeed"]; c.timeoutIntervalForRequest = 30; c.timeoutIntervalForResource = limite
    let s = URLSession(configuration: c), espera = DispatchSemaphore(value: 0)
    defer { s.finishTasksAndInvalidate() }
    var saida: Result<URL, Error> = .failure(Falha.resposta)
    s.downloadTask(with: u) { onde, resposta, erro in
      defer { espera.signal() }
      if let e = erro { saida = .failure(e); return }
      if let h = resposta as? HTTPURLResponse, h.statusCode != 200 { return }
      guard let onde = onde else { return }
      let meu = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)   // the session deletes its own
      saida = Result { try FileManager.default.moveItem(at: onde, to: meu); return meu }
    }.resume()
    espera.wait()
    return try saida.get()
  }

  private static func rodar(_ caminho: String, _ args: [String]) -> Bool {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: caminho); p.arguments = args
    p.standardOutput = FileHandle.nullDevice; p.standardError = FileHandle.nullDevice
    do { try p.run() } catch { return false }
    p.waitUntilExit()
    return p.terminationStatus == 0
  }

  private static func soma(_ f: URL) throws -> String {
    SHA256.hash(data: try Data(contentsOf: f, options: .mappedIfSafe)).map { String(format: "%02x", $0) }.joined()
  }

  private static func fazer(_ v: String) throws {
    guard lugarServe else { throw Falha.lugar }
    let fm = FileManager.default, app = Bundle.main.bundleURL, nome = "Unfeed-\(v).zip"

    // 1. what GitHub says about the file
    let ficha = try buscar(pastaDeTeste?.appendingPathComponent("release.json")
      ?? URL(string: "https://api.github.com/repos/lavinialencar/unfeed/releases/tags/v\(v)")!, limite: 60)
    defer { try? fm.removeItem(at: ficha) }
    guard let j = try JSONSerialization.jsonObject(with: Data(contentsOf: ficha)) as? [String: Any],
          let a = (j["assets"] as? [[String: Any]])?.first(where: { $0["name"] as? String == nome }),
          let digest = a["digest"] as? String, digest.hasPrefix("sha256:"), digest.count == 71 else { throw Falha.resposta }

    // 2. the file, always from our own releases
    let zip = try buscar(pastaDeTeste?.appendingPathComponent(nome)
      ?? URL(string: "\(Versao.pagina)/releases/download/v\(v)/\(nome)")!, limite: 900)
    defer { try? fm.removeItem(at: zip) }
    guard try "sha256:" + soma(zip) == digest.lowercased() else { throw Falha.soma }

    // 3. unpacked next to the app, on the same disk
    let obra = try fm.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: app, create: true)
    var guardar = false
    defer { if !guardar { try? fm.removeItem(at: obra) } }
    guard rodar("/usr/bin/ditto", ["-x", "-k", zip.path, obra.path]) else { throw Falha.arquivo }
    let novo = obra.appendingPathComponent("Unfeed.app"), ficha2 = novo.appendingPathComponent("Contents/Info.plist")
    guard let info = NSDictionary(contentsOf: ficha2),
          info["CFBundleIdentifier"] as? String == idPublico, info["CFBundleShortVersionString"] as? String == v,
          rodar("/usr/bin/codesign", ["--verify", "--deep", "--strict", novo.path]) else { throw Falha.pacote }
    if let minimo = info["LSMinimumSystemVersion"] as? String {
      let s = ProcessInfo.processInfo.operatingSystemVersion
      guard !Versao.maisNova(minimo, que: "\(s.majorVersion).\(s.minorVersion).\(s.patchVersion)") else { throw Falha.pacote }
    }
    // a copy built at home has its own identifier, and the data belongs to it
    if let id = Bundle.main.bundleIdentifier, id != idPublico {
      guard rodar("/usr/libexec/PlistBuddy", ["-c", "Set CFBundleIdentifier \(id)", ficha2.path]),
            rodar("/usr/bin/codesign", ["--force", "--deep", "--sign", "-", "-i", id, novo.path]) else { throw Falha.pacote }
    }

    // 4. the swap: only the contents, so the Dock icon stays. The old ones come back if the new ones don't go in
    let dentro = app.appendingPathComponent("Contents"), velho = obra.appendingPathComponent("old")
    do { try fm.moveItem(at: dentro, to: velho) } catch { throw Falha.troca }
    do {
      if chaveDeTeste("YT_FALHAR_TROCA") != nil { throw Falha.troca }
      try fm.moveItem(at: novo.appendingPathComponent("Contents"), to: dentro)
    } catch {
      do { try fm.moveItem(at: velho, to: dentro) } catch { guardar = true }   // never deletes the only copy
      throw Falha.troca
    }
    guardar = true   // still in use by this process: reabrir() deletes it after the app quits
    sobra = obra
  }
  private static var sobra: URL?

  /// Quits and opens the new version. The helper waits for this process to end, for up to a minute.
  static func reabrir() {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/bin/sh")
    p.arguments = ["-c", "i=0; while kill -0 \"$1\" 2>/dev/null; do i=$((i+1)); [ $i -gt 300 ] && exit 1; sleep 0.2; done; [ -n \"$3\" ] && rm -rf \"$3\"; [ -n \"$4\" ] || /usr/bin/open \"$2\"",
                   "unfeed", String(ProcessInfo.processInfo.processIdentifier), Bundle.main.bundlePath, sobra?.path ?? "", Janela.testando ? "no" : ""]
    do { try p.run() } catch { NSLog("unfeed: could not reopen: \(error)") }
    NSApp.terminate(nil)
  }
}

extension Janela {
  func atualizarApp() {
    guard let v = Versao.disponivel, !Atualizador.andando else { return }
    guard Atualizador.lugarServe else { abrirVersaoNova(); return }
    avisoCurto(tr("Atualizando…"))
    Atualizador.atualizar(para: v) { [weak self] r in
      switch r {
      case .success: self?.ajustesJanela?.window?.close(); Atualizador.reabrir()
      case .failure(let e):
        NSLog("unfeed: update failed: \(e)")
        self?.ajustesJanela?.montar()
        self?.avisoCurto(tr("Não deu pra atualizar. Baixe pela página."))
        self?.abrirVersaoNova()
      }
    }
    ajustesJanela?.montar()   // the row shows that it is on the way
  }
}
