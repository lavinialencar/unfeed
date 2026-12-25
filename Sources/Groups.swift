// Channel groups, per-channel memory, hidden words, sponsor segments
// and page transition without showing the underlying page.
import AppKit
import CryptoKit
import WebKit

struct Grupo: Codable { var nome: String; var canais: [Atalho] }
enum Grupos {
  static var todos: [Grupo] {
    get { UserDefaults.standard.data(forKey: "grupos").flatMap { try? JSONDecoder().decode([Grupo].self, from: $0) } ?? [] }
    set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: "grupos") }
  }
  static func tem(_ g: Grupo, _ caminhos: [String]) -> Bool {
    g.canais.contains { c in !Set([c.chave] + (c.outros ?? [])).isDisjoint(with: caminhos) }
  }
}
// what to remember for a channel; empty = uses Settings
struct MemoriaCanal: Codable { var nome: String; var vel: Double?; var leg: Bool?; var qual: String? }

func jsonDe(_ x: Any) -> String {
  (try? JSONSerialization.data(withJSONObject: x)).flatMap { String(data: $0, encoding: .utf8) } ?? "null"
}

extension Janela {
  // ---------- page transition: the bottom tab only appears when the requested page has loaded ----------
  func abrirNaAba(_ caminho: String, ponto: [String: Any]? = nil) {
    guard caminho.hasPrefix("/"), let u = URL(string: SITE + caminho) else { return }
    let doVideo = player != nil && web === player, daMusica = abaAtual == ABA_MUSICA
    if doVideo { encolherPlayer() }
    if daMusica { navegarAba(ABA_INICIAL) }   // YouTube Music is a different site: the page opens on Home
    let v = web
    guard doVideo || daMusica else { v.load(URLRequest(url: u)); return }
    esconderAteChegar(v, caminho)
    // navigating inside the site is much faster; only works with the full channel URL from the clicked link
    guard let p = ponto, v.url?.host == "www.youtube.com", !v.isLoading else { v.load(URLRequest(url: u)); return }
    let vez = vezDaEspera
    v.callAsyncJavaScript("return window.telaIr ? await window.telaIr(c, p) : false", arguments: ["c": caminho, "p": p], in: nil, in: .page) { [weak self, weak v] r in
      if case .success(let ok) = r, (ok as? Bool) == true { return }
      guard vez == self?.vezDaEspera else { return }   // another page was asked for meanwhile
      v?.load(URLRequest(url: u))
    }
  }
  static func pontoDoCanal(_ caminho: String, _ outros: [String]) -> [String: Any]? {
    guard let id = ([caminho] + outros).first(where: { $0.hasPrefix("/channel/UC") })?.dropFirst("/channel/".count) else { return nil }
    return ["commandMetadata": ["webCommandMetadata": ["url": caminho, "webPageType": "WEB_PAGE_TYPE_CHANNEL", "rootVe": 3611] as [String: Any]],
            "browseEndpoint": ["browseId": String(id), "canonicalBaseUrl": caminho]]
  }
  private func esconderAteChegar(_ v: WKWebView, _ caminho: String) {
    vezDaEspera += 1
    let vez = vezDaEspera, comeco = Date()
    var prontas = 0   // two consecutive reads: the first might happen before WebKit renders the new page
    v.alphaValue = 0
    let roda = NSProgressIndicator()
    roda.style = .spinning
    roda.frame = NSRect(x: fundo.bounds.midX - 16, y: fundo.bounds.midY - 16, width: 32, height: 32)
    roda.autoresizingMask = [.minXMargin, .maxXMargin, .minYMargin, .maxYMargin]
    func sair() { roda.removeFromSuperview() }
    func olhar() {
      // switched tabs, opened the full video, or requested another page: the latest request wins
      guard vez == vezDaEspera, web === v, v.alphaValue == 0 else { sair(); return }
      let passou = Date().timeIntervalSince(comeco)
      if passou > 0.35, roda.superview == nil { fundo.addSubview(roda, positioned: .below, relativeTo: moldura.superview != nil ? moldura : alca); roda.startAnimation(nil) }
      v.evaluateJavaScript("!!(window.telaChegou && window.telaChegou(\(textoJS(caminho))))") { [weak self, weak v] r, _ in
        guard let self = self, let v = v, vez == self.vezDaEspera, self.web === v, v.alphaValue == 0 else { sair(); return }
        prontas = (r as? Bool) == true ? prontas + 1 : 0
        if prontas >= 2 || passou > 8 {
          sair(); v.alphaValue = 1
          if !self.semMovimento { self.animar(v, "opacity", de: 0, para: 1, 0.2) }
        } else { DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { olhar() } }
      }
    }
    olhar()
  }

  // ---------- groups ----------
  static func gruposJSON() -> String {
    jsonDe(Grupos.todos.map { g in ["nome": g.nome, "canais": g.canais.map { c in
      ["nome": c.nome, "caminho": ([c.chave] + (c.outros ?? [])).first { $0.hasPrefix("/channel/UC") } ?? c.chave, "chaves": [c.chave] + (c.outros ?? [])] as [String: Any] }] as [String: Any] })
  }
  func gruposMudaram() {
    atualizarScripts(claro: claro)
    for v in paginas.values { v.evaluateJavaScript("window.telaGrupos && window.telaGrupos(\(Janela.gruposJSON()))") }
  }
  // channel Groups submenu: check and uncheck, or create a new one with the channel already inside
  func menuDeGrupos(novo: ((Atalho) -> Void)? = nil, _ canal: @escaping () -> Atalho) -> NSMenu {
    MenuPreguicoso { [weak self] m in
      let a = canal(), caminhos = [a.chave] + (a.outros ?? [])
      for (i, g) in Grupos.todos.enumerated() {
        let dentro = Grupos.tem(g, caminhos)
        m.addItem(ItemAcao(g.nome, marcado: dentro) {
          var t = Grupos.todos; guard t.indices.contains(i), t[i].nome == g.nome else { return }
          if dentro { t[i].canais.removeAll { c in !Set([c.chave] + (c.outros ?? [])).isDisjoint(with: caminhos) } } else { t[i].canais.append(a) }
          Grupos.todos = t; self?.gruposMudaram()
          self?.avisoCurto(String(format: tr(dentro ? "Saiu de %@" : "Entrou em %@"), g.nome))
        })
      }
      if m.numberOfItems > 0 { m.addItem(.separator()) }
      m.addItem(ItemAcao(tr("Novo grupo…"), "mais") {
        if let novo = novo { novo(a); return }
        self?.pedirNome(tr("Novo grupo"), "") { nome in
          guard !Grupos.todos.contains(where: { $0.nome == nome }) else { self?.avisoCurto(tr("Já existe um grupo com esse nome")); return }
          Grupos.todos.append(Grupo(nome: nome, canais: [a])); self?.gruposMudaram()
          self?.avisoCurto(String(format: tr("Entrou em %@"), nome))
        }
      })
    }
  }
  func itensDeGrupos() -> [NSMenuItem] {
    let t = Grupos.todos
    guard !t.isEmpty else { return [titulo(tr("Grupos")), titulo(tr("Botão direito num canal pra criar um"))] }
    let organizar = NSMenu()
    for i in t.indices { organizar.addItem(sub(t[i].nome, nil, menuDoGrupo(i))) }
    return [titulo(tr("Grupos"))] + t.map { g in ItemAcao(g.nome, "lista") { [weak self] in self?.abrirGrupo(g.nome) } } + [sub(tr("Organizar grupos"), "ajustes", organizar)]
  }
  func menuDoGrupo(_ i: Int) -> NSMenu {
      let g = Grupos.todos[i]
      return menu([[ItemAcao(tr("Renomear…"), "ajustes") { [weak self] in
        self?.pedirNome(tr("Renomear grupo"), g.nome) { n in
          var t = Grupos.todos; guard t.indices.contains(i), t[i].nome == g.nome else { return }
          guard !t.enumerated().contains(where: { $0.offset != i && $0.element.nome == n }) else { self?.avisoCurto(tr("Já existe um grupo com esse nome")); return }
          t[i].nome = n; Grupos.todos = t; self?.gruposMudaram() }
      }, ItemAcao(tr("Apagar grupo"), "apagar") { [weak self] in
        var t = Grupos.todos; guard t.indices.contains(i), t[i].nome == g.nome else { return }
        t.remove(at: i); Grupos.todos = t; self?.gruposMudaram(); self?.avisoCurto(tr("Grupo apagado"))
      }], g.canais.isEmpty ? [] : [titulo(tr("Clique pra tirar do grupo"))] + g.canais.map { c in
        ItemAcao(c.nome, "fechar") { [weak self] in
          var t = Grupos.todos; guard t.indices.contains(i), t[i].nome == g.nome else { return }
          t[i].canais.removeAll { $0.chave == c.chave }; Grupos.todos = t; self?.gruposMudaram() }
      }])
  }
  // from the Channels page: group assembled or edited there
  func salvarGrupo(_ d: [String: Any]) {
    let nome = String((d["nome"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)), original = d["original"] as? String ?? ""
    guard !nome.isEmpty else { return }
    var t = Grupos.todos
    let i = original.isEmpty ? nil : t.firstIndex { $0.nome == original }
    guard !t.enumerated().contains(where: { $0.offset != i && $0.element.nome == nome }) else { avisoCurto(tr("Já existe um grupo com esse nome")); return }
    let antes = i.map { t[$0].canais } ?? []
    let canais = (d["canais"] as? [[String: Any]] ?? []).compactMap { c -> Atalho? in
      guard let k = c["caminho"] as? String, k.hasPrefix("/") else { return nil }
      let outros = c["outros"] as? [String] ?? []
      guard var a = antes.first(where: { !Set([$0.chave] + ($0.outros ?? [])).isDisjoint(with: [k] + outros) }) else { return Atalho(chave: k, nome: c["nome"] as? String ?? "", outros: outros) }
      a.outros = Array(Set((a.outros ?? []) + [k] + outros)).sorted()   // the other addresses of the same channel, learned now
      return a
    }
    if let i = i { t[i] = Grupo(nome: nome, canais: canais) } else { t.append(Grupo(nome: nome, canais: canais)) }
    Grupos.todos = t; gruposMudaram(); avisoCurto(tr(i == nil ? "Grupo criado" : "Grupo salvo"))
  }
  func apagarGrupo(_ nome: String) {
    guard Grupos.todos.contains(where: { $0.nome == nome }) else { return }
    Grupos.todos.removeAll { $0.nome == nome }; gruposMudaram(); avisoCurto(tr("Grupo apagado"))
  }
  func abrirGrupo(_ nome: String) { irEChamar(ABA_INSCRICOES, "telaAbrirGrupo", nome) }
  // empty name = new group
  func montarGrupo(_ nome: String) { irEChamar("/feed/channels", "telaMontarGrupo", nome) }
  private func irEChamar(_ aba: String, _ funcao: String, _ nome: String) {
    if player != nil && web === player { encolherPlayer() }
    if abaAtual != aba { navegarAba(aba) }
    vezDoGrupo += 1
    let vez = vezDoGrupo
    let v = web, js = "return !!(window.\(funcao) && await window.\(funcao)(n))"
    if let u = v.url, u.path != aba { v.load(URLRequest(url: enderecoDaAba(aba))) }
    // the page might still be loading: retry until it responds
    func tentar(_ n: Int) {
      guard n < 40, web === v, vez == vezDoGrupo else { return }   // another group was chosen meanwhile
      v.callAsyncJavaScript(js, arguments: ["n": nome], in: nil, in: .page) { r in
        if case .success(let ok) = r, (ok as? Bool) == true { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { tentar(n + 1) }
      }
    }
    tentar(0)
  }
  func pedirNome(_ pergunta: String, _ atual: String, _ depois: @escaping (String) -> Void) {
    let limpo = { (s: String) in String(s.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)) }
    if Janela.testando { if !limpo(nomeNoTeste).isEmpty { depois(limpo(nomeNoTeste)) }; return }
    let a = NSAlert(), campo = NSTextField(frame: NSRect(x: 0, y: 0, width: 240, height: 24))
    a.messageText = pergunta; campo.stringValue = atual; campo.placeholderString = tr("Nome do grupo")
    a.accessoryView = campo; a.addButton(withTitle: "OK"); a.addButton(withTitle: tr("Cancelar"))
    a.window.initialFirstResponder = campo
    let fim = { (r: NSApplication.ModalResponse) in if r == .alertFirstButtonReturn, !limpo(campo.stringValue).isEmpty { depois(limpo(campo.stringValue)) } }
    if let w = window { a.beginSheetModal(for: w, completionHandler: fim) } else { fim(a.runModal()) }
  }

  // ---------- per-channel memory ----------
  static var memoria: [String: MemoriaCanal] {
    get { UserDefaults.standard.data(forKey: "memoriaCanais").flatMap { try? JSONDecoder().decode([String: MemoriaCanal].self, from: $0) } ?? [:] }
    set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: "memoriaCanais") }
  }
  static func memoriaJSON() -> String { (try? JSONEncoder().encode(memoria)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}" }
  func lembrarDoCanal(_ id: String, _ nome: String, _ mudar: (inout MemoriaCanal) -> Void) {
    var t = Janela.memoria, m = t[id] ?? MemoriaCanal(nome: nome)
    mudar(&m); m.nome = nome
    t[id] = m.vel == nil && m.leg == nil && m.qual == nil ? nil : m
    Janela.memoria = t
    atualizarScripts(claro: claro)
    player?.evaluateJavaScript("window.telaMemoria && window.telaMemoria(\(Janela.memoriaJSON()))")
  }
  func menuDaMemoria(_ d: [String: Any]) -> NSMenuItem? {
    guard let id = d["canalId"] as? String, id.hasPrefix("UC") else { return nil }
    let nome = d["canal"] as? String ?? "", vel = d["vel"] as? Double ?? 1, qual = d["qual"] as? String ?? "", leg = d["legenda"] as? Bool ?? false
    let m = Janela.memoria[id]
    let item = { [weak self] (t: String, _ on: Bool, _ f: @escaping (inout MemoriaCanal, Bool) -> Void) -> NSMenuItem in
      ItemAcao(t, marcado: on) { self?.lembrarDoCanal(id, nome) { f(&$0, !on) }; self?.avisoCurto(tr(on ? "Não lembro mais disso neste canal" : "Vou lembrar neste canal")) }
    }
    var g: [NSMenuItem] = [item(String(format: tr("Velocidade %@"), Janela.velocidade(vel)), m?.vel == vel) { $0.vel = $1 ? vel : nil }]
    if d["podeLegenda"] as? Bool == true { g.append(item(tr(leg ? "Legenda ligada" : "Legenda desligada"), m?.leg == leg) { $0.leg = $1 ? leg : nil }) }
    if let q = Janela.qualidades.first(where: { $0.0 == qual })?.1 { g.append(item(String(format: tr("Qualidade %@"), tr(q)), m?.qual == qual) { $0.qual = $1 ? qual : nil }) }
    let fim = m == nil ? [] : [ItemAcao(tr("Esquecer tudo deste canal"), "apagar") { [weak self] in
      self?.lembrarDoCanal(id, nome) { $0.vel = nil; $0.leg = nil; $0.qual = nil }; self?.avisoCurto(tr("Canal esquecido")) } as NSMenuItem]
    return sub(tr("Lembrar neste canal"), "conta", menu([g, fim]))
  }
  static func velocidade(_ v: Double) -> String {
    let s = String(format: "%g", (v * 100).rounded() / 100)
    return (idiomaAtual == .en ? s : s.replacingOccurrences(of: ".", with: ",")) + "x"
  }

  // ---------- hidden words ----------
  static var palavras: String { UserDefaults.standard.string(forKey: "palavras") ?? "" }
  static func palavrasJSON() -> String {
    jsonDe(palavras.split(whereSeparator: { ",;\n".contains($0) }).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty })
  }
  func mudarPalavras(_ s: String) {
    guard s != Janela.palavras else { return }
    UserDefaults.standard.set(s, forKey: "palavras")
    atualizarScripts(claro: claro)
    for v in todasPaginas { v.evaluateJavaScript("window.telaPalavras && window.telaPalavras(\(Janela.palavrasJSON()))") }
  }

  // ---------- sponsorship (SponsorBlock) ----------
  static var pulaPatrocinio: Bool { UserDefaults.standard.bool(forKey: "pularPatrocinio") }
  func mudarPatrocinio(_ ligado: Bool) {
    UserDefaults.standard.set(ligado, forKey: "pularPatrocinio")
    if ligado, let id = idDoVideo(player?.url) { buscarTrechos(id) }
    else { player?.evaluateJavaScript("window.telaTrechos && window.telaTrechos('', [])") }
  }
  // Only the beginning of the hashed video code is sent (first 4 characters of SHA-256): the service responds for multiple videos
  // and the choice is made here, so it never learns which video is playing.
  func buscarTrechos(_ id: String) {
    guard Janela.pulaPatrocinio, idDeVideoValido(id) else { return }
    let hash = SHA256.hash(data: Data(id.utf8)).map { String(format: "%02x", $0) }.joined().prefix(4)
    guard let u = URL(string: "https://sponsor.ajay.app/api/skipSegments/\(hash)?categories=%5B%22sponsor%22%5D&actionTypes=%5B%22skip%22%5D") else { return }
    URLSession.shared.dataTask(with: URLRequest(url: u, timeoutInterval: 8)) { [weak self] d, _, _ in
      guard let d = d, let l = try? JSONSerialization.jsonObject(with: d) as? [[String: Any]],
            let v = l.first(where: { $0["videoID"] as? String == id }), let s = v["segments"] as? [[String: Any]] else { return }
      let trechos: [[Double]] = s.compactMap { x in
        guard let t = x["segment"] as? [Double], t.count == 2, t[1] - t[0] >= 1, (x["votes"] as? Int ?? 0) >= 0 else { return nil }
        return [t[0], t[1], x["videoDuration"] as? Double ?? 0]
      }
      guard !trechos.isEmpty else { return }
      DispatchQueue.main.async { if Janela.pulaPatrocinio { self?.player?.evaluateJavaScript("window.telaTrechos && window.telaTrechos('\(id)', \(jsonDe(trechos)))") } }
    }.resume()
  }
}
