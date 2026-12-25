// Export and import: settings, groups, queue, channels, and shortcuts in a single file to back up or move to another Mac.
// Login, account, and last played are excluded.
import AppKit
import UniformTypeIdentifiers

enum Copia {
  static let ligas = ["pularPatrocinio", "comShorts", "comIsca", "comVistos", "comMembros", "comTraduzido", "semComentarios", "semPiPAoSair", "semRecomendacoes", "temaClaro", "semPT", "semBloqueio", "semAvisoVersao"]
  // key -> accepted values: the file could come from anywhere
  static var escolhas: [String: [String]] {
    let l = Janela.linguas.map { $0.0 } + ["nao"]
    return ["qualidade": Janela.qualidades.map { $0.0 }, "dublagem": l, "legenda": l, "idioma": ["auto"] + Idioma.allCases.map { $0.rawValue }, "abasEstilo": ["icone", "ambos", "texto"], "preCarregar": ["desligado", "principais", "todas"]]
  }
  static let canais = ["canaisFixados", "canaisEscondidos"]

  static func dados() -> Data {
    let u = UserDefaults.standard; var a: [String: Any] = [:]
    let guardado = u.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "") ?? [:]
    for k in ligas { if let v = guardado[k] as? Bool { a[k] = v } }
    for k in escolhas.keys { if let v = guardado[k] as? String { a[k] = v } }
    if let v = guardado["palavras"] as? String { a["palavras"] = v }
    if let v = guardado["zoom"] as? Double { a["zoom"] = v }
    for k in ["abasOcultas", "vistos"] { if let v = guardado[k] as? [String] { a[k] = v } }
    if !Teclado.mudados.isEmpty { a["atalhos"] = Teclado.mudados }
    for k in ["grupos", "memoriaCanais", "fila"] + canais { if let d = guardado[k] as? Data, let j = try? JSONSerialization.jsonObject(with: d) { a[k] = j } }
    let f = ISO8601DateFormatter()
    return (try? JSONSerialization.data(withJSONObject: ["app": "Unfeed", "formato": 1, "quando": f.string(from: Date()), "ajustes": a] as [String: Any], options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])) ?? Data()
  }
  // validate everything before touching anything; nil = not an Unfeed file
  static func ler(_ d: Data) -> [String: Any?]? {
    guard d.count < 10_000_000, let j = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any], j["app"] as? String == "Unfeed", (j["formato"] as? Int ?? 99) <= 1, let a = j["ajustes"] as? [String: Any] else { return nil }
    // what the file does not have is stored as nil, so importing clears it here too (o[k] = nil would drop the key)
    var o: [String: Any?] = [:]
    func por(_ k: String, _ v: Any?) { o.updateValue(v, forKey: k) }
    func dado<T: Codable>(_ k: String, _ t: T.Type, _ filtro: (T) -> T) { por(k, a[k].flatMap { try? JSONSerialization.data(withJSONObject: $0) }.flatMap { try? JSONDecoder().decode(t, from: $0) }.flatMap { try? JSONEncoder().encode(filtro($0)) }) }
    for k in ligas { por(k, a[k] as? Bool) }
    for (k, v) in escolhas { por(k, (a[k] as? String).flatMap { v.contains($0) ? $0 : nil }) }
    por("palavras", (a["palavras"] as? String).map { String($0.prefix(2000)) })
    por("zoom", (a["zoom"] as? Double).flatMap { (0.5...3).contains($0) ? $0 : nil })
    por("abasOcultas", (a["abasOcultas"] as? [String]).map { $0.filter { x in SECOES.contains { $0.caminho == x } } })
    por("vistos", (a["vistos"] as? [String]).map { Array($0.filter(idDeVideoValido).suffix(1500)) })
    por("atalhos", (a["atalhos"] as? [String: String]).map { $0.filter { k, v in Teclado.todas.contains { $0.id == k } && (v.isEmpty || Tecla(texto: v) != nil) } })
    let certos = { (l: [Atalho]) in l.filter { $0.chave.hasPrefix("/") && !$0.chave.hasPrefix("//") } }
    dado("grupos", [Grupo].self) { $0.map { Grupo(nome: String($0.nome.prefix(40)), canais: certos($0.canais)) } }
    dado("memoriaCanais", [String: MemoriaCanal].self) { $0.filter { $0.key.hasPrefix("UC") } }
    dado("fila", [ItemFila].self) { $0.filter { idDeVideoValido($0.id) } }
    for k in canais { dado(k, [Atalho].self, certos) }
    return o
  }
  static func aplicar(_ o: [String: Any?]) {
    for (k, v) in o { if let v = v { UserDefaults.standard.set(v, forKey: k) } else { UserDefaults.standard.removeObject(forKey: k) } }
    UserDefaults.standard.synchronize()
  }
  // state before importing, in case the user wants to revert
  static var pasta: URL { FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent(Janela.testando ? "UnfeedTeste" : "Unfeed") }
  static func guardarAntes() -> Bool {
    try? FileManager.default.createDirectory(at: pasta, withIntermediateDirectories: true)
    return (try? dados().write(to: pasta.appendingPathComponent("antes-de-importar.json"), options: .atomic)) != nil
  }
}

extension Janela {
  func exportarAjustes() {
    let p = NSSavePanel(), f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
    p.nameFieldStringValue = "Unfeed \(f.string(from: Date())).json"; p.allowedContentTypes = [.json]
    guard p.runModal() == .OK, let u = p.url else { return }
    do { try Copia.dados().write(to: u, options: .atomic); avisoCurto(tr("Ajustes exportados")) } catch { NSAlert(error: error).runModal() }
  }
  func importarAjustes() {
    let p = NSOpenPanel(); p.allowedContentTypes = [.json]; p.allowsMultipleSelection = false
    guard p.runModal() == .OK, let u = p.url else { return }
    let a = NSAlert()
    guard let d = try? Data(contentsOf: u), let o = Copia.ler(d) else {
      a.messageText = tr("Este arquivo não é uma cópia do Unfeed."); a.runModal(); return
    }
    a.messageText = tr("Trocar os ajustes deste Mac pelos do arquivo?")
    a.informativeText = tr("Grupos, fila, atalhos e escolhas daqui são substituídos. Antes, guardo uma cópia dos atuais. O Unfeed fecha e abre de novo.")
    a.addButton(withTitle: tr("Importar")); a.addButton(withTitle: tr("Cancelar"))
    guard a.runModal() == .alertFirstButtonReturn else { return }
    guard Copia.guardarAntes() else { let e = NSAlert(); e.messageText = tr("Não consegui guardar a cópia dos ajustes atuais. Nada mudou."); e.runModal(); return }
    Copia.aplicar(o); reabrir()
  }
  private func reabrir() {
    let c = NSWorkspace.OpenConfiguration(); c.createsNewApplicationInstance = true
    NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: c) { app, erro in
      // moved or renamed since it was opened: closing now would leave the user with nothing
      DispatchQueue.main.async { if app != nil { NSApp.terminate(nil) } else if let e = erro { NSAlert(error: e).runModal() } }
    }
  }
}
