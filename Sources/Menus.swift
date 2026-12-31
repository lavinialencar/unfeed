// Right-click menus: video, channel, playlist, top icons, and corner video.
// The page says what is under the mouse (page.js) and the app builds a native Mac menu with what can be done there.
import AppKit
import WebKit

// ---------- shortcut memory: this Mac only ----------
struct Atalho: Codable, Equatable {
  var chave: String            // channel path, playlist ID, or video ID
  var nome: String
  var extra: String? = nil     // video channel; in playlists, the last played video in it
  var outros: [String]? = nil  // other addresses for the same channel (/@name and /channel/UC...)
}
enum Lembrar: String {
  case canaisFixados, canaisEscondidos, canaisVistos, listasTocadas, listasAbertas, videosVistos
  var itens: [Atalho] {
    guard let d = UserDefaults.standard.data(forKey: rawValue) else { return [] }
    return (try? JSONDecoder().decode([Atalho].self, from: d)) ?? []
  }
  func guardar(_ a: [Atalho]) { UserDefaults.standard.set(try? JSONEncoder().encode(a), forKey: rawValue) }
  func porNaFrente(_ a: Atalho, max: Int = 12) { guardar(Array(([a] + itens.filter { x in Set([x.chave] + (x.outros ?? [])).isDisjoint(with: [a.chave] + (a.outros ?? [])) }).prefix(max))) }
  func tirar(_ chave: String) { guardar(itens.filter { $0.chave != chave && !($0.outros ?? []).contains(chave) }) }
  func tem(_ chave: String) -> Bool { itens.contains { $0.chave == chave || ($0.outros ?? []).contains(chave) } }
}

// ---------- components ----------
final class ItemAcao: NSMenuItem {
  var fazer: (() -> Void)?
  convenience init(_ titulo: String, _ simbolo: String? = nil, marcado: Bool = false, _ fazer: @escaping () -> Void) {
    self.init(title: Janela.curto(titulo), action: #selector(rodar), keyEquivalent: "")
    if titulo.count > 48 { toolTip = titulo }
    self.fazer = fazer
    target = self
    state = marcado ? .on : .off
    if let s = simbolo { image = icone(s, tamanho: 18) }
  }
  @objc func rodar() { fazer?() }
}
// submenu that only fetches what it shows when opened
final class MenuPreguicoso: NSMenu, NSMenuDelegate {
  var montar: ((MenuPreguicoso) -> Void)?
  private var montado = false
  convenience init(_ montar: @escaping (MenuPreguicoso) -> Void) {
    self.init(title: ""); self.montar = montar; delegate = self
  }
  func menuNeedsUpdate(_ menu: NSMenu) { if !montado { montado = true; montar?(self) } }
}
// app page: removes from the default menu what does not work in here (new window and download file)
final class Pagina: WKWebView {
  override func willOpenMenu(_ menu: NSMenu, with event: NSEvent) {
    super.willOpenMenu(menu, with: event)
    let fora = ["OpenLinkInNewWindow", "DownloadLinkedFile", "OpenImageInNewWindow", "DownloadImage", "OpenMediaInNewWindow", "DownloadMedia"]
    menu.items.filter { i in fora.contains { i.identifier?.rawValue == "WKMenuItemIdentifier" + $0 } }.forEach(menu.removeItem)
  }
}
// top icons with right click
final class AbasDoTopo: NSSegmentedControl {
  func segmento(em p: NSPoint) -> Int? {
    guard segmentCount > 0, bounds.contains(p) else { return nil }
    // automatic width (with text): estimates by content and distributes actual width in the same proportion
    let fonte = font ?? .systemFont(ofSize: 13)
    let l = (0..<segmentCount).map { i -> CGFloat in
      if width(forSegment: i) > 0 { return width(forSegment: i) }
      let t = label(forSegment: i) ?? "", temIcone = image(forSegment: i) != nil
      return (t as NSString).size(withAttributes: [.font: fonte]).width + (temIcone ? 20 + (t.isEmpty ? 0 : 4) : 0) + 20
    }
    var x = p.x * l.reduce(0, +) / bounds.width
    for (i, w) in l.enumerated() { if x < w { return i }; x -= w }
    return segmentCount - 1
  }
  func centro(_ i: Int) -> CGFloat {
    var dentro: [CGFloat] = []
    for x in stride(from: CGFloat(1), to: bounds.width, by: 2) where segmento(em: NSPoint(x: x, y: bounds.midY)) == i { dentro.append(x) }
    return dentro.isEmpty ? 0 : (dentro[0] + dentro[dentro.count - 1]) / 2
  }
}

// test copy only: how long from the click until the video asks to play
enum Cronometro {
  static var inicio = Date(), nome = ""
  static func comecar(_ n: String) { inicio = Date(); nome = n; anotar("click") }
  static func anotar(_ o: String) {
    guard Janela.testando, let d = chaveDeTeste("YT_DEPURAR") else { return }
    let l = "\(nome) \(o) \(Int(Date().timeIntervalSince(inicio) * 1000))\n", f = URL(fileURLWithPath: d + "/tempos.txt")
    if let h = try? FileHandle(forWritingTo: f) { h.seekToEndOfFile(); h.write(l.data(using: .utf8)!); try? h.close() } else { try? l.write(to: f, atomically: true, encoding: .utf8) }
  }
}

extension Janela {
  static func curto(_ s: String) -> String { s.count > 48 ? s.prefix(47).trimmingCharacters(in: .whitespaces) + "…" : s }
  // in testing, the window is nearly invisible or off-screen: without this, WebKit considers it covered and pauses the video
  static func semOclusao(_ v: WKWebView) {
    let sel = NSSelectorFromString("_setWindowOcclusionDetectionEnabled:")
    guard testando, v.responds(to: sel) else { return }
    typealias F = @convention(c) (AnyObject, Selector, Bool) -> Void
    unsafeBitCast(v.method(for: sel), to: F.self)(v, sel, false)
  }
  static let testando = chaveDeTeste("YT_DEPURAR") != nil

  // in the test copy, the menu never appears on screen: kept hidden to be checked and triggered by command
  func abrirMenu(_ m: NSMenu, embaixoDe v: NSView? = nil, x: CGFloat = 0) {
    m.autoenablesItems = false
    if Janela.testando { menuDeTeste = m; return }
    DispatchQueue.main.async {
      if let v = v { m.popUp(positioning: nil, at: NSPoint(x: x, y: v.isFlipped ? v.bounds.maxY + 6 : -6), in: v) }
      else { m.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil) }
    }
  }
  func titulo(_ t: String) -> NSMenuItem {
    let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""); i.isEnabled = false; return i
  }
  func sub(_ t: String, _ simbolo: String?, _ m: NSMenu) -> NSMenuItem {
    let i = NSMenuItem(title: Janela.curto(t), action: nil, keyEquivalent: "")
    if let s = simbolo { i.image = icone(s, tamanho: 18) }
    m.autoenablesItems = false; i.submenu = m; return i
  }
  func menu(_ grupos: [[NSMenuItem]]) -> NSMenu {
    let m = NSMenu(); m.autoenablesItems = false
    for g in grupos where !g.isEmpty {
      if m.numberOfItems > 0 { m.addItem(.separator()) }
      g.forEach(m.addItem)
    }
    return m
  }
  func copiar(_ s: String, _ aviso: String = tr("Link copiado")) {
    if Janela.testando { copiadoNoTeste = s } else { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(s, forType: .string) }
    avisarNaPagina(aviso, web)
  }
  func linkECompanhia(_ endereco: String) -> [NSMenuItem] {
    [ItemAcao(tr("Copiar link"), "link") { [weak self] in self?.copiar(endereco) },
     ItemAcao(tr("Abrir no navegador"), "abrirfora") { if !Janela.testando, let u = URL(string: endereco) { abrirForaDoApp(u) } }]
  }
  // YouTube page where you can ask things (correct login and cookies)
  var paginaDoYouTube: WKWebView? {
    let boa = { (v: WKWebView?) -> Bool in v?.url?.host == "www.youtube.com" }
    return boa(web) ? web : boa(paginas[ABA_INICIAL]) ? paginas[ABA_INICIAL] : paginas.values.first(where: boa)
  }
  func perguntar(_ js: String, _ args: [String: Any], em v: WKWebView? = nil, _ depois: @escaping (Any?) -> Void) {
    guard let v = v ?? paginaDoYouTube else { depois(nil); return }
    v.callAsyncJavaScript(js, arguments: args, in: nil, in: .page) { r in
      if case .success(let x) = r { depois(x is NSNull ? nil : x) } else { depois(nil) }
    }
  }
  func avisoCurto(_ t: String) { avisarNaPagina(t, web) }

  // ---------- queue: play next ----------
  func tocarEmSeguida(_ id: String, _ nome: String, _ canal: String) {
    guard idDeVideoValido(id) else { return }
    if player == nil && fila.isEmpty { adicionarNaFila(["id": id, "titulo": nome, "canal": canal], de: web); return }
    if idDoVideo(player?.url) == id { avisoCurto(tr("Já está tocando")); return }
    if let i = fila.firstIndex(where: { $0.id == id }) {
      if i > 0 { moverNaFila(i, para: 0) }
    } else {
      adicionarNaFila(["id": id, "titulo": nome, "canal": canal], de: web)
      if let i = fila.firstIndex(where: { $0.id == id }), i > 0 { moverNaFila(i, para: 0) }
    }
    avisoCurto(tr("Toca em seguida"))
  }
  func porVariosNaFila(_ v: [[String: Any]]) {
    var n = 0
    for d in v {
      guard let id = d["id"] as? String, idDeVideoValido(id), !fila.contains(where: { $0.id == id }), idDoVideo(player?.url) != id else { continue }
      if player == nil && fila.isEmpty { abrirVideo("/watch?v=\(id)", mini: true); n += 1; continue }
      fila.append(ItemFila(id: id, titulo: d["titulo"] as? String ?? "", canal: d["canal"] as? String ?? "")); n += 1
      if (d["canal"] as? String ?? "").isEmpty { completarDados(id) }
    }
    filaMudou()
    avisoCurto(n == 0 ? tr("Já estavam na fila") : n == 1 ? tr("1 vídeo na fila") : String(format: tr("%d vídeos na fila"), n))
  }

  // ---------- video menu ----------
  func menuDeVideo(_ d: [String: Any], de origem: WKWebView?) -> NSMenu? {
    guard let id = d["id"] as? String, idDeVideoValido(id) else { return nil }
    let nome = d["titulo"] as? String ?? "", canal = d["canal"] as? String ?? "", caminhoCanal = d["caminhoCanal"] as? String ?? ""
    let caminho = (d["caminho"] as? String).flatMap { URL(string: SITE + $0) }.flatMap(caminhoDeVideo) ?? "/watch?v=\(id)"
    let salvo = d["salvo"] as? Bool ?? false
    let doCartao = { [weak self, weak origem] (qual: String) in
      self?.perguntar("return await window.telaOpcaoDoCartao(q)", ["q": qual], em: origem) { _ in }
    }
    var grupos: [[NSMenuItem]] = [[
      ItemAcao(tr("Tocar agora"), "play") { [weak self] in self?.abrirVideo(caminho) },
      ItemAcao(tr("Tocar no canto"), "pip") { [weak self] in self?.abrirVideo(caminho, mini: true) },
      ItemAcao(tr("Tocar em seguida"), "emseguida") { [weak self] in self?.tocarEmSeguida(id, nome, canal) },
      ItemAcao(tr("Adicionar à fila"), "fila") { [weak self, weak origem] in self?.adicionarNaFila(["id": id, "titulo": nome, "canal": canal], de: origem) },
    ], [
      ItemAcao(tr(salvo ? "Tirar do Assistir mais tarde" : "Assistir mais tarde"), "maistarde") { [weak self, weak origem] in
        self?.perguntar("await window.telaMaisTarde(id)", ["id": id], em: origem) { _ in } },
    ] + (d["meu"] as? Bool == true ? [] : [ItemAcao(tr("Salvar em playlist…"), "salvar") { [weak self] in
        if d["conta"] as? Bool == true { doCartao("salvar") } else { self?.avisoCurto(tr("Entre na sua conta pra salvar vídeos")) } }])]
    grupos.append(itensDeBaixar(id, nome, canal) + (d["selecionar"] as? Bool != true ? [] : [
      ItemAcao(tr("Selecionar vídeos"), "selecionar") { [weak origem] in origem?.evaluateJavaScript("window.telaSelecionar && window.telaSelecionar(\(textoJS(id)))") }]))
    if !caminhoCanal.isEmpty { grupos.append([sub(canal.isEmpty ? tr("Canal") : canal, "conta", menuDeCanal(caminhoCanal, canal))]) }
    grupos.append(linkECompanhia("https://youtu.be/\(id)"))
    if d["conta"] as? Bool == true, d["meu"] as? Bool != true {
      grupos.append([ItemAcao(tr("Não tenho interesse"), "seminteresse") { doCartao("interesse") },
                     ItemAcao(tr("Não recomendar este canal"), "naorecomendar") { doCartao("recomendar") }])
    }
    return menu(grupos)
  }

  func itensDeBaixar(_ id: String, _ nome: String, _ canal: String) -> [NSMenuItem] {
    [ItemAcao(tr("Baixar vídeo…"), "baixar") { [weak self] in self?.pedirBaixa([(id, nome, canal)]) },
     ItemAcao(tr("Baixar a transcrição…"), "transcricao") { [weak self] in self?.pedirBaixa([(id, nome, canal)], texto: true) },
     ItemAcao(tr("Baixar a capa"), "capa") { [weak self] in self?.baixarCapas([(id, nome, canal)]) }]
  }

  // ---------- channel menu, with newest videos ----------
  func menuDeCanal(_ caminho: String, _ nome: String) -> NSMenu {
    MenuPreguicoso { [weak self] m in self?.montarCanal(m, caminho, nome) }
  }
  func montarCanal(_ m: NSMenu, _ caminho: String, _ nomeVisto: String) {
    let listas = ItemAcao(tr("Playlists do canal"), "playlists") { [weak self] in self?.abrirNaAba(caminho + "/playlists") }
    let espera = titulo(tr("Buscando os vídeos mais novos…"))
    var nome = nomeVisto, outros = [caminho]
    let abrir = ItemAcao(tr("Abrir o canal"), "conta") { [weak self] in self?.abrirNaAba(caminho, ponto: Janela.pontoDoCanal(caminho, outros)) }
    let grupos = sub(tr("Pôr num grupo"), "lista", menuDeGrupos { Atalho(chave: caminho, nome: nome, outros: outros) })
    let fixado = Lembrar.canaisFixados.tem(caminho)
    let fixar = ItemAcao(tr(fixado ? "Desafixar dos atalhos" : "Fixar nos atalhos"), fixado ? "desafixar" : "fixar") { [weak self] in
      if fixado { Lembrar.canaisFixados.guardar(Lembrar.canaisFixados.itens.filter { $0.chave != caminho && !($0.outros ?? []).contains(caminho) }) }
      else { Lembrar.canaisFixados.porNaFrente(Atalho(chave: caminho, nome: nome, outros: outros), max: 20) }
      self?.avisoCurto(tr(fixado ? "Desafixado" : "Fixado: botão direito em Inscrições"))
    }
    let esconder = ItemAcao(tr("Esconder este canal"), "esconder") { [weak self] in
      Lembrar.canaisEscondidos.porNaFrente(Atalho(chave: caminho, nome: nome, outros: outros), max: 300)
      self?.aplicarEscondidos()
      self?.avisoCurto(tr("Canal escondido. Pra voltar: botão direito no Início"))
    }
    for i in [abrir, listas, .separator(), titulo(tr("Mais novos")), espera, .separator(), grupos, fixar, esconder, .separator()] { m.addItem(i) }
    linkECompanhia(SITE + caminho).forEach(m.addItem)
    perguntar("return await window.telaCanal(c)", ["c": caminho]) { [weak self, weak m] r in
      guard let self = self else { return }
      let d = r as? [String: Any], v = (d?["videos"] as? [[String: Any]]) ?? []
      if let n = d?["nome"] as? String, !n.isEmpty { nome = n }
      outros = Array(Set([caminho, d?["arroba"] as? String ?? "", (d?["id"] as? String).map { $0.isEmpty ? "" : "/channel/" + $0 } ?? ""].filter { !$0.isEmpty })).sorted()
      self.completarCanal(Atalho(chave: caminho, nome: nome, outros: outros))
      guard let m = m else { return }
      let onde = m.index(of: espera); guard onde >= 0 else { return }
      guard !v.isEmpty else { espera.title = tr("Nenhum vídeo encontrado agora"); return }
      m.removeItem(at: onde)
      var novos: [NSMenuItem] = v.prefix(6).map { x in
        let id = x["id"] as? String ?? ""
        return ItemAcao(x["titulo"] as? String ?? "", "play") { [weak self] in self?.abrirVideo("/watch?v=\(id)") }
      }
      let cinco = v.prefix(5).map { x -> [String: Any] in var y = x; y["canal"] = nome; return y }
      if cinco.count > 1 { novos.append(ItemAcao(String(format: tr("Pôr os %d mais novos na fila"), cinco.count), "fila") { [weak self] in self?.porVariosNaFila(cinco) }) }
      for (k, i) in novos.enumerated() { m.insertItem(i, at: onde + k) }
    }
  }
  // hidden or pinned before the menu knew the channel's other address: it is filled in now, or half of its videos would stay
  func completarCanal(_ a: Atalho) {
    for l in [Lembrar.canaisEscondidos, .canaisFixados] {
      var t = l.itens
      guard let i = t.firstIndex(where: { $0.chave == a.chave }), !Set(a.outros ?? []).isSubset(of: [a.chave] + (t[i].outros ?? [])) else { continue }
      t[i].outros = a.outros; if t[i].nome.isEmpty { t[i].nome = a.nome }
      l.guardar(t); if l == .canaisEscondidos { aplicarEscondidos() }
    }
  }
  func aplicarEscondidos() {
    atualizarScripts(claro: claro)
    for v in todasPaginas { v.evaluateJavaScript("window.telaEsconder && window.telaEsconder(\(Janela.escondidosJSON()))") }
  }
  static func escondidosJSON() -> String {
    let todos = Lembrar.canaisEscondidos.itens.flatMap { [$0.chave] + ($0.outros ?? []) }
    let d = try? JSONSerialization.data(withJSONObject: Array(Set(todos)).sorted())
    return d.flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
  }

  // ---------- playlist menu ----------
  func menuDeLista(_ d: [String: Any]) -> NSMenu? {
    guard let lista = d["lista"] as? String, lista.range(of: "^[\\w-]{2,80}$", options: .regularExpression) != nil else { return nil }
    let tocar = (d["tocar"] as? String).flatMap { URL(string: SITE + $0) }.flatMap(caminhoDeVideo)
    var primeiros: [NSMenuItem] = []
    if let t = tocar { primeiros.append(ItemAcao(tr("Tocar"), "play") { [weak self] in self?.abrirVideo(t) }) }
    primeiros.append(ItemAcao(tr("Ver a lista"), "playlists") { [weak self] in self?.abrirNaAba("/playlist?list=" + lista) })
    primeiros.append(ItemAcao(tr("Pôr tudo na fila"), "fila") { [weak self] in
      self?.perguntar("return await window.telaLista(l, 50)", ["l": lista]) { r in
        guard let v = r as? [[String: Any]], !v.isEmpty else { self?.avisoCurto(tr("Não deu pra ler essa playlist")); return }
        self?.porVariosNaFila(v)
      }
    })
    return menu([primeiros, linkECompanhia(SITE + "/playlist?list=" + lista)])
  }

  // ---------- top icon menus ----------
  func menuDaAba(_ s: Secao, filtros: [[String: Any]] = []) -> NSMenu {
    let canais = { [weak self] (l: [Atalho]) -> [NSMenuItem] in
      l.compactMap { a in self.map { $0.sub(a.nome, "conta", $0.menuDeCanal(a.chave, a.nome)) } }
    }
    var g: [[NSMenuItem]] = []
    switch s.simbolo {
    case "inicio":
      if !filtros.isEmpty {
        g.append([titulo(tr("O que mostrar"))] + filtros.prefix(14).map { f in
          let n = f["nome"] as? String ?? ""
          return ItemAcao(n, marcado: f["atual"] as? Bool ?? false) { [weak self] in self?.filtrarInicio(n) }
        })
      }
      let esc = Lembrar.canaisEscondidos.itens
      if !esc.isEmpty {
        let m = menu([[titulo(tr("Clique pra mostrar de novo"))] + esc.map { a in
          ItemAcao(a.nome, "mostrar") { [weak self] in Lembrar.canaisEscondidos.tirar(a.chave); self?.aplicarEscondidos(); self?.avisoCurto(tr("Canal de volta")) } }])
        g.append([sub(tr("Canais escondidos"), "esconder", m)])
      }
    case "inscricoes":
      g.append(itensDeGrupos())
      let f = Lembrar.canaisFixados.itens
      g.append([titulo(tr("Canais fixados"))] + (f.isEmpty ? [titulo(tr("Botão direito num canal pra fixar aqui"))] : canais(f)))
      let com = UserDefaults.standard.bool(forKey: "comShorts")
      g.append([ItemAcao(tr("Mostrar Shorts"), "shorts", marcado: com) { [weak self] in self?.mudarOpcao("comShorts", !com, attr: "tela-com-shorts") }])
    case "maistarde":
      let m = MenuPreguicoso { [weak self] m in
        guard let self = self else { return }
        let espera = self.titulo(tr("Buscando…")); m.addItem(espera)
        self.perguntar("return await window.telaLista(l, 12)", ["l": "WL"]) { [weak m] r in
          let v = r as? [[String: Any]] ?? []
          guard let m = m else { return }
          guard !v.isEmpty else { espera.title = tr("Nada salvo, ou a conta não está conectada"); return }
          m.removeAllItems()
          for x in v { let id = x["id"] as? String ?? ""
            m.addItem(ItemAcao(x["titulo"] as? String ?? "", "play") { [weak self] in self?.abrirVideo("/watch?v=\(id)&list=WL") }) }
        }
      }
      g.append([sub(tr("Tocar um dos salvos"), "play", m),
                ItemAcao(tr("Pôr tudo na fila"), "fila") { [weak self] in
                  self?.perguntar("return await window.telaLista(l, 50)", ["l": "WL"]) { r in
                    guard let v = r as? [[String: Any]], !v.isEmpty else { self?.avisoCurto(tr("Nada salvo, ou a conta não está conectada")); return }
                    self?.porVariosNaFila(v)
                  } }])
    case "playlists":
      let t = Lembrar.listasTocadas.itens.prefix(8), a = Lembrar.listasAbertas.itens.filter { x in !t.contains { $0.chave == x.chave } }.prefix(8)
      if !t.isEmpty {
        g.append([titulo(tr("Continuar de onde parou"))] + t.map { l in
          ItemAcao(l.nome, "play") { [weak self] in self?.abrirVideo("/watch?v=\(l.extra ?? "")&list=\(l.chave)") } })
      }
      if !a.isEmpty {
        g.append([titulo(tr("Abertas por último"))] + a.map { l in ItemAcao(l.nome, "playlists") { [weak self] in self?.abrirNaAba("/playlist?list=" + l.chave) } })
      }
      if t.isEmpty && a.isEmpty { g.append([titulo(tr("As playlists que você tocar ou abrir aparecem aqui"))]) }
    case "canais":
      let f = Lembrar.canaisFixados.itens, v = Lembrar.canaisVistos.itens.filter { x in !Lembrar.canaisFixados.tem(x.chave) }.prefix(8)
      if !f.isEmpty { g.append([titulo(tr("Fixados"))] + canais(f)) }
      if !v.isEmpty { g.append([titulo(tr("Visitados por último"))] + canais(Array(v))) }
      if f.isEmpty && v.isEmpty { g.append([titulo(tr("Os canais que você abrir aparecem aqui"))]) }
    case "historico":
      let v = Lembrar.videosVistos.itens
      if v.isEmpty { g.append([titulo(tr("Os vídeos que você assistir aparecem aqui"))]) }
      else {
        g.append([titulo(tr("Assistidos por último"))] + v.map { x in ItemAcao(x.nome, "play") { [weak self] in self?.abrirVideo("/watch?v=" + x.chave) } })
        g.append([ItemAcao(tr("Limpar esta lista"), "apagar") { Lembrar.videosVistos.guardar([]) }])
      }
    case "musica":
      if let m = paginaMusica {
        let apertar = { (sel: String) in { [weak m] in _ = m?.evaluateJavaScript("document.querySelector('ytmusic-player-bar \(sel)')?.click()") } }
        g.append([ItemAcao(tr("Tocar ou pausar"), "play", apertar("#play-pause-button")),
                  ItemAcao(tr("Próxima"), "proximo", apertar(".next-button")),
                  ItemAcao(tr("Anterior"), "anterior", apertar(".previous-button"))])
      }
    default: break
    }
    var fim: [NSMenuItem] = []
    if let v = paginas[s.caminho] { fim.append(ItemAcao(tr("Atualizar"), "atualizar") { [weak v] in _ = v?.reload() }) }
    else { fim.append(ItemAcao(tr("Abrir"), s.simbolo) { [weak self] in self?.navegarAba(s.caminho) }) }
    if s.caminho != ABA_INICIAL {
      fim.append(ItemAcao(tr("Tirar da barra"), "esconder") { [weak self] in
        let i = NSMenuItem(); i.representedObject = s.caminho; self?.alternarAba(i) })
    }
    g.append(fim)
    return menu(g)
  }
  // the Mac bar gets right-clicked before the icons (and opens its menu): that is why it is caught on event arrival
  func vigiarCliqueDireito() {
    olhoDireito = NSEvent.addLocalMonitorForEvents(matching: [.rightMouseDown, .leftMouseDown]) { [weak self] e in
      guard let self = self, e.type == .rightMouseDown || e.modifierFlags.contains(.control),
            let w = self.secoes.window, e.window === w, w.attachedSheet == nil else { return e }
      if let i = self.secoes.segmento(em: self.secoes.convert(e.locationInWindow, from: nil)) { self.clicouDireitoNaAba(i); return nil }
      return e
    }
  }
  func clicouDireitoNaAba(_ i: Int) {
    let abas = abasVisiveis
    guard abas.indices.contains(i) else { return }
    let s = abas[i], x = secoes.centro(i) - 20
    guard s.simbolo == "inicio", let v = paginas[ABA_INICIAL] else { abrirMenu(menuDaAba(s), embaixoDe: secoes, x: x); return }
    // filters come from the Home page; if it takes too long, the menu opens without them
    var abriu = false
    let abrir = { [weak self] (f: [[String: Any]]) in
      guard let self = self, !abriu else { return }
      abriu = true; self.abrirMenu(self.menuDaAba(s, filtros: f), embaixoDe: self.secoes, x: x)
    }
    v.evaluateJavaScript("window.telaFiltros ? window.telaFiltros() : []") { r, _ in abrir(r as? [[String: Any]] ?? []) }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { abrir([]) }
  }
  func filtrarInicio(_ nome: String) {
    if web !== paginas[ABA_INICIAL] {
      if abaAtual == ABA_INICIAL, player != nil && web === player { encolherPlayer() } else { navegarAba(ABA_INICIAL) }
    }
    perguntar("return await window.telaFiltrar(n)", ["n": nome], em: paginas[ABA_INICIAL]) { _ in }
  }

  // ---------- large video: only what is used ----------
  func menuDoPlayer(_ d: [String: Any]) -> NSMenu? {
    guard let id = d["id"] as? String, idDeVideoValido(id) else { return nil }
    let link = "https://youtu.be/\(id)", loop = d["loop"] as? Bool ?? false, legenda = d["legenda"] as? Bool ?? false
    let naPagina = { [weak self] (js: String) in { _ = self?.player?.evaluateJavaScript(js) } }
    var meio: [NSMenuItem] = [ItemAcao(tr("Repetir este vídeo"), "repetir", marcado: loop, naPagina("window.telaLoop()"))]
    if d["podeLegenda"] as? Bool == true { meio.append(ItemAcao(tr("Legenda"), "legenda", marcado: legenda, naPagina("window.telaLegenda()"))) }
    return menu([[
      ItemAcao(tr("Miniplayer"), "miniplayer") { [weak self] in self?.encolherPlayer() },
      ItemAcao(tr("Vídeo flutuante"), "pip") { [weak self] in self?.alternarPiP() },
    ], meio, menuDaMemoria(d).map { [$0] } ?? [], itensDeBaixar(id, d["titulo"] as? String ?? id, d["canal"] as? String ?? ""), [
      ItemAcao(tr("Copiar foto deste momento"), "foto") { [weak self] in self?.copiarFoto() },
      ItemAcao(tr("Copiar link"), "link") { [weak self] in self?.copiar(link) },
      ItemAcao(tr("Copiar link neste ponto"), "link") { [weak self] in self?.copiarLinkNoPonto(link) },
    ]])
  }
  func copiarFoto() {
    player?.evaluateJavaScript("window.telaFoto ? window.telaFoto() : ''") { [weak self] r, _ in
      guard let self = self else { return }
      guard let s = r as? String, let v = s.firstIndex(of: ","), let d = Data(base64Encoded: String(s[s.index(after: v)...])), let i = NSImage(data: d) else {
        self.avisoCurto(tr("Não deu pra copiar a foto deste vídeo")); return
      }
      if Janela.testando { try? d.write(to: URL(fileURLWithPath: chaveDeTeste("YT_DEPURAR")! + "/foto-video.png")) }
      else { NSPasteboard.general.clearContents(); NSPasteboard.general.writeObjects([i]) }
      self.avisoCurto(tr("Foto copiada"))
    }
  }
  func copiarLinkNoPonto(_ link: String) {
    player?.evaluateJavaScript("(window.telaEstado && window.telaEstado() || {}).t || 0") { [weak self] r, _ in
      self?.copiar(link + "?t=\(Int((r as? Double) ?? 0))", tr("Link copiado neste ponto"))
    }
  }

  // ---------- corner video ----------
  func menuDoMini() -> NSMenu {
    let id = idDoVideo(player?.url) ?? "", link = "https://youtu.be/\(id)"
    var controles = [ItemAcao(tr("Tocar ou pausar"), "play") { [weak self] in self?.tocarOuPausar() }]
    controles.append(ItemAcao(tr("Próximo vídeo"), "proximo") { [weak self] in self?.proximoVideo() })
    if !Troca.antes.isEmpty { controles.append(ItemAcao(tr("Vídeo anterior"), "anterior") { [weak self] in self?.videoAnterior() }) }
    controles.append(ItemAcao(tr("Voltar pro vídeo grande"), "youtube") { [weak self] in self?.crescerPlayer() })
    controles.append(ItemAcao(tr("Vídeo flutuante"), "pip") { [weak self] in self?.alternarPiP() })
    return menu([controles, [
      ItemAcao(tr("Copiar link"), "link") { [weak self] in self?.copiar(link) },
      ItemAcao(tr("Copiar link neste ponto"), "link") { [weak self] in self?.copiarLinkNoPonto(link) },
    ], [ItemAcao(tr("Fechar o vídeo"), "fechar") { [weak self] in self?.fecharPlayer() }]])
  }

  // ---------- page notices ----------
  func pediuMenu(_ d: [String: Any], de origem: WKWebView?) {
    var m: NSMenu?
    switch d["tipo"] as? String {
    case "video": m = menuDeVideo(d, de: origem)
    case "lista": m = menuDeLista(d)
    case "player": m = menuDoPlayer(d)
    case "canal":
      if let c = d["caminho"] as? String, c.hasPrefix("/") { m = menuDeCanal(c, d["nome"] as? String ?? "") }
    case "grupos":   // the + button of a channel on the Channels page
      if let c = d["caminho"] as? String, c.hasPrefix("/") {
        let a = Atalho(chave: c, nome: d["nome"] as? String ?? "", outros: d["outros"] as? [String])
        m = menuDeGrupos(novo: { [weak origem] x in origem?.evaluateJavaScript("window.telaNovoGrupo(\(textoJS(x.chave)))") }) { a }
      }
    case "grupo": if let i = Grupos.todos.firstIndex(where: { $0.nome == d["nome"] as? String }) { m = menuDoGrupo(i) }
    default: break
    }
    if let m = m { abrirMenu(m) }
  }
  func anotarVisita(_ d: [String: Any]) {
    let nome = d["nome"] as? String ?? ""
    switch d["tipo"] as? String {
    case "canal": if let c = d["caminho"] as? String { Lembrar.canaisVistos.porNaFrente(Atalho(chave: c, nome: nome, outros: d["outros"] as? [String])) }
    case "lista": if let l = d["lista"] as? String { Lembrar.listasAbertas.porNaFrente(Atalho(chave: l, nome: nome)) }
    case "video":
      guard let id = d["id"] as? String, idDeVideoValido(id) else { return }
      Lembrar.videosVistos.porNaFrente(Atalho(chave: id, nome: d["titulo"] as? String ?? id, extra: d["canal"] as? String))
      if let l = d["lista"] as? String, let n = d["nomeLista"] as? String { Lembrar.listasTocadas.porNaFrente(Atalho(chave: l, nome: n, extra: id)) }
    default: break
    }
  }

  // ---------- test mode ----------
  // menu.txt: "ver" describes the saved menu; "abrir Nome" opens the submenu; "clicar A > B" triggers the item; "aba N" and "mini" perform the actual right click
  func comandoDeMenu(_ c: String, _ pasta: URL) {
    func desenhar(_ m: NSMenu, _ n: Int) -> String {
      m.items.map { i in
        let t = i.isSeparatorItem ? "---" : (i.state == .on ? "* " : "") + i.title + (i.submenu != nil ? " >" : "") + (i.isEnabled ? "" : " (texto)") + (i.image == nil && i.isEnabled && !i.isSeparatorItem ? " [sem ícone]" : "")
        return String(repeating: "    ", count: n) + t + (i.submenu.map { $0.items.isEmpty ? "" : "\n" + desenhar($0, n + 1) } ?? "")
      }.joined(separator: "\n")
    }
    func achar(_ caminho: String) -> NSMenuItem? {
      var m = menuDeTeste, item: NSMenuItem?
      for parte in caminho.components(separatedBy: " > ") {
        if let mm = m { mm.delegate?.menuNeedsUpdate?(mm) }
        item = m?.items.first { $0.title == parte } ?? m?.items.first { $0.title.hasPrefix(parte) }
        m = item?.submenu
      }
      if let mm = m { mm.delegate?.menuNeedsUpdate?(mm) }
      return item
    }
    let q = c.split(separator: " ", maxSplits: 1).map(String.init)
    var saida = "ok"
    switch q.first {
    case "ver": if let m = menuDeTeste { m.delegate?.menuNeedsUpdate?(m); saida = desenhar(m, 0) } else { saida = "SEM MENU" }
    case "abrir": saida = achar(q[1]) == nil ? "NAO ACHEI" : "ok"
    case "clicar":
      if let i = achar(q[1]), let m = i.menu, i.isEnabled { m.performActionForItem(at: m.index(of: i)) } else { saida = "NAO ACHEI" }
    case "esquecer": menuDeTeste = nil
    case "fila":   // menu of line N of the list opened by lista.txt
      let l = janelaLista?.contentView, n = Int(q[1]) ?? 0
      func linhas(_ v: NSView) -> [LinhaFila] { (v as? LinhaFila).map { [$0] } ?? v.subviews.flatMap(linhas) }
      let achadas = l.map(linhas)?.sorted { $0.convert($0.bounds, to: nil).maxY > $1.convert($1.bounds, to: nil).maxY } ?? []
      if achadas.indices.contains(n), let e = NSEvent.mouseEvent(with: .rightMouseDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 1) { menuDeTeste = achadas[n].menu(for: e) } else { saida = "sem linha" }
    case "estilo": UserDefaults.standard.set(q[1], forKey: "abasEstilo"); montarAbas()
    case "segmentos":   // where the Mac actually draws each icon vs where the account says it is
      let filhos = (secoes.cell?.accessibilityChildren() ?? secoes.accessibilityChildren() ?? []).compactMap { $0 as? NSAccessibilityProtocol }
      saida = filhos.enumerated().map { i, f in
        let r = secoes.window!.convertFromScreen(f.accessibilityFrame()), p = secoes.convert(NSPoint(x: r.midX, y: r.midY), from: nil)
        return "\(i)>\(secoes.segmento(em: p) ?? -1) (\(Int(r.width)))"
      }.joined(separator: " ")
    case "copiado": saida = copiadoNoTeste
    case "irpara": navegarAba(q[1])
    case "contayoutube": configuracoes()
    case "voltar": voltar(); saida = web === player ? "player" : abaAtual
    case "alivio": aliviarMemoria(critico: q[1] == "critico"); saida = paginas.keys.sorted().joined(separator: " ") + (reserva == nil ? "" : " +reserva")
    case "atualizar": atualizarAbasPorTras()
    case "processos":   // each living page: tab, process, opacity, asleep or not
      saida = (paginas.map { ($0.key, $0.value) } + (player.map { [("player", $0)] } ?? [])).map { "\($0.0) \($0.1.value(forKey: "_webProcessIdentifier") ?? 0) \($0.1.alphaValue) \($0.1.isHidden ? "dorme" : "acordada") \($0.1.isLoading)" }.joined(separator: "\n")
    case "naaba":   // "tab|script": runs it in that page, in view or not; the answer goes to naaba.txt
      let p = q[1].split(separator: "|", maxSplits: 1).map(String.init)
      (p[0] == "player" ? player : p[0] == "reserva" ? reserva : paginas[p[0]])?.evaluateJavaScript(p[1]) { r, e in
        try? "\(r ?? e?.localizedDescription ?? "nil")".write(to: pasta.appendingPathComponent("naaba.txt"), atomically: true, encoding: .utf8)
      }
    case "nome": nomeNoTeste = q[1]
    case "reabrir": _ = (NSApp.delegate as? Delegado)?.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false)
    case "pre": let i = NSMenuItem(); i.representedObject = q[1]; escolherPre(i)   // "desligado", "principais", "todas"
    case "pref": let f = q[1].split(separator: " ").map(String.init); mudarPref(f[0], f[1])
    case "quadros":   // where the mini sits, how opaque it is, who has the keyboard
      saida = "janela=\(window?.isVisible ?? false) mini=\(moldura.superview != nil ? "\(moldura.frame)" : "-") opac=\(moldura.alphaValue) fundo=\(fundo.bounds.size) pip=\(emPiP) teclado=\(window?.firstResponder.map { $0 === web ? "pagina" : "\(type(of: $0))" } ?? "-") reserva=\(reserva?.url?.absoluteString ?? "-")"
    case "pulo": saida = "\(filaBotao.title) \(filaBotao.layer?.animationKeys() ?? []) \(filaBotao.layer?.presentation()?.transform.m11 ?? 1)"
    case "busca": if let b = busca?.searchField { window?.makeFirstResponder(b) }
    case "puxarmini":   // "dx dy": press, move, release
      let p = q[1].split(separator: " ").compactMap { Double($0) }
      if let w = window, moldura.superview != nil {
        let o = fundo.convert(NSPoint(x: moldura.frame.minX + 60, y: moldura.frame.minY + 60), to: nil)
        for (t, k) in [(NSEvent.EventType.leftMouseDown, 0.0), (.leftMouseDragged, 0.5), (.leftMouseDragged, 1), (.leftMouseUp, 1)] {
          if let e = NSEvent.mouseEvent(with: t, location: NSPoint(x: o.x + p[0] * k, y: o.y + p[1] * k), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1) {
            t == .leftMouseDown ? moldura.mouseDown(with: e) : t == .leftMouseUp ? moldura.mouseUp(with: e) : moldura.mouseDragged(with: e)
          }
        }
      }
    case "janela":   // "fora": opaque, with only 2 points at the screen edge, to photograph animation; "volta": as before
      if let w = window, let t = NSScreen.screens.map({ $0.frame.maxX }).max() {
        if q[1] == "fora" { w.setFrameOrigin(NSPoint(x: t - 2, y: 60)); w.alphaValue = 1 } else { w.alphaValue = 0.02; w.center() }
        saida = "\(w.windowNumber) \(w.frame)"
      }
    case "devagar": duracaoNoTeste = Double(q[1]) ?? 0.34
    case "vigiar":   // for N seconds, every 20 ms: what is in view (v = large video, otherwise tab opacity)
      let fim = Date().addingTimeInterval(Double(q[1]) ?? 5); var l: [String] = []
      Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { [weak self] t in
        guard let self = self else { return }
        l.append("\(Int(Date().timeIntervalSince1970 * 1000)) \(self.web === self.player ? "v" : String(format: "%.2f", self.web.alphaValue))")
        if Date() > fim { t.invalidate(); try? l.joined(separator: "\n").write(to: pasta.appendingPathComponent("vigia.txt"), atomically: true, encoding: .utf8) }
      }
    case "palavras": mudarPalavras(q.count > 1 ? q[1] : "")
    case "filtro": let f = q[1].split(separator: " ").map(String.init); mudarFiltro(f[0], f[1] == "sim")
    case "visto": anotarVisto(q[1])
    case "patrocinio": mudarPatrocinio(q[1] == "sim")
    case "sair": NSApp.terminate(nil)
    case "tamanho": if let w = window, let l = Double(q[1].split(separator: " ")[0]), let h = Double(q[1].split(separator: " ")[1]) { w.setContentSize(NSSize(width: l, height: h)) }
    case "notificacoes": notificacoes()
    case "pedir": pedidoDeBaixa = nil; pedirBaixa(q[1].split(separator: " ").map { (String($0), "Video " + $0, "") })
    case "pedido":   // "som m4a", "video 720", "pasta /x", "ok", "falta sim" or nothing: what the download window says
      let p = q.count > 1 ? q[1].split(separator: " ", maxSplits: 1).map(String.init) : []
      switch p.first {
      case "som": pedidoDeBaixa?.escolher(true, p[1])
      case "video": pedidoDeBaixa?.escolher(false, p[1])
      case "texto": pedidoDeBaixa?.escolherTexto(p[1])
      case "pasta": pedidoDeBaixa?.mudarPasta(p[1])
      case "ok": pedidoDeBaixa?.confirmar()
      case "falta": Ferramenta.falsa = p[1] == "sim"
      case "fechar": pedidoDeBaixa?.fechar()
      default: break
      }
      saida = pedidoDeBaixa?.resumo ?? "sem pedido"
    case "baixas": saida = Baixas.unica.itens.map { "\($0.fase.rawValue) \(Int($0.parte * 100)) \($0.nomeDoFormato) \($0.titulo) \($0.arquivo ?? $0.motivo ?? "")" }.joined(separator: "\n") + "\nbotao=\(window?.toolbar?.items.contains { $0.itemIdentifier == .baixas } ?? false) lista=\(popoverBaixas != nil)"
    case "baixacancelar": if let b = Baixas.unica.itens.first(where: { $0.fase == .baixando }) { Baixas.unica.tirar(b.chave) }
    case "coberta": saida = todaCoberta() ? "coberta" : "a vista"
    case "baixalimpar": Baixas.unica.limparProntas()
    case "baixarepetir": if let b = Baixas.unica.itens.first(where: { $0.fase == .falhou }) { Baixas.unica.tentarDeNovo(b.chave) }
    case "fotobaixa":   // draws the download window or the list off-screen
      let q = [q[0]] + q[1].split(separator: " ").map(String.init)
      let v: NSView? = q[1] == "janela" ? pedidoDeBaixa?.janela.contentView : popoverBaixas?.contentViewController?.view
      if let v = v {
        if v.window == nil { let j = NSPanel(contentRect: v.bounds, styleMask: [.borderless], backing: .buffered, defer: true); j.contentView = v; janelaLista = j }
        v.window?.appearance = NSAppearance(named: q.count > 2 ? .aqua : .darkAqua); v.layoutSubtreeIfNeeded()
        if let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) {
          v.effectiveAppearance.performAsCurrentDrawingAppearance {
            NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep); NSColor.windowBackgroundColor.setFill(); v.bounds.fill(); NSGraphicsContext.restoreGraphicsState()
            v.cacheDisplay(in: v.bounds, to: rep)
          }
          try? rep.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("baixa-\(q[1]).png"))
        }
      } else { saida = "sem vista" }
    case "bloqueio":   // "sim", "nao", or several in a row ("sim nao"); "ver" only tells
      q[1].split(separator: " ").filter { $0 != "ver" }.forEach { mudarBloqueio($0 == "sim") }; saida = "\(Bloqueio.ligado) \(Bloqueio.carregado)"
    case "som":   // is the Mac sound cut on? (1 = yes) and does the app still hold the video?
      let g = NSSelectorFromString("_mediaMutedState")
      if let p = player { saida = "mudo=\(p.responds(to: g) ? (p.value(forKey: "_mediaMutedState") as? Int ?? -1) : -2) segura=\(retomarPausado) tem=\(p.responds(to: NSSelectorFromString("_setPageMuted:")))" }
    case "versao":   // "1.9.0": pretends to be that version and checks for real
      Versao.deTeste = q[1]; UserDefaults.standard.removeObject(forKey: "versaoVista"); UserDefaults.standard.removeObject(forKey: "versaoTentada"); verVersao()
    case "ublockjs": Bloqueio.porDentro(q[1]) { r in try? r.write(to: pasta.appendingPathComponent("ublock.txt"), atomically: true, encoding: .utf8) }; saida = "asked"
    case "atualizarapp": atualizarApp(); saida = "andando=\(Atualizador.andando) serve=\(Atualizador.lugarServe)"
    case "versaover": saida = "daqui=\(Versao.daqui) nova=\(Versao.disponivel ?? "-") avisada=\(UserDefaults.standard.string(forKey: "versaoAvisada") ?? "-") 1.10>1.9=\(Versao.maisNova("1.10.0", que: "1.9.0")) 1.9>1.10=\(Versao.maisNova("1.9.0", que: "1.10.0")) igual=\(Versao.maisNova("1.6", que: "1.6.0")) lixo=\(Versao.maisNova("abc", que: "1.0"))"
    case "ajusteclicar":   // presses a button of Settings by its title
      ajustesJanela = ajustesJanela ?? Ajustes(dono: self); ajustesJanela?.montar()
      let b = ajustesJanela?.window?.contentView?.vistasDentro.compactMap { $0 as? BotaoComAcao }.filter { $0.title == q[1] } ?? []
      b.last?.performClick(nil); saida = "\(b.count) botoes"
    case "rede":   // "ver" tells what shows, "tentar" presses the button; the connection itself is cut outside, in the YT_PORTA proxy
      if q[1] == "tentar" { telaSemRede?.vistasDentro.compactMap { $0 as? BotaoCheio }.first?.performClick(nil) }
      if q[1].hasPrefix("foto"), let v = telaSemRede {   // foto or fotoclaro
        if q[1] == "fotoclaro" { alternarTema() }; v.layoutSubtreeIfNeeded()
        if let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) {
          v.cacheDisplay(in: v.bounds, to: rep); try? rep.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("janela-rede.png"))
        }
      }
      saida = "tela=\(telaSemRede?.superview != nil) caidas=\(semRede.count) vigia=\(vigiaDeRede != nil) erro=\(ultimoErroDeRede)"
    case "links": saida = q[1].split(separator: " ").map { "\(Links.destino(URL(string: String($0))!))" }.joined(separator: "\n")
    case "abrirlink": abrirLinks(q[1].split(separator: " ").compactMap { URL(string: String($0)) })
    case "exportar": try? Copia.dados().write(to: URL(fileURLWithPath: q[1]))
    case "importar": if let d = try? Data(contentsOf: URL(fileURLWithPath: q[1])), let o = Copia.ler(d) { saida = Copia.guardarAntes() ? "ok" : "sem copia"; Copia.aplicar(o) } else { saida = "recusado" }
    case "atalhos": saida = (NSApp.mainMenu?.items ?? []).flatMap { $0.submenu?.items ?? [] }.filter { !$0.keyEquivalent.isEmpty }.map { "\($0.title)=\(Tecla($0.keyEquivalent, $0.keyEquivalentModifierMask).desenho)" }.joined(separator: "\n")
    case "tecla":   // "id código letra mods": actually presses the key on that action button in the shortcuts window
      abrirAtalhos(); let p = q[1].split(separator: " ").map(String.init)
      func todos(_ x: NSView) -> [NSView] { [x] + x.subviews.flatMap(todos) }
      if let v = atalhosJanela?.window?.contentView, let b = todos(v).compactMap({ $0 as? BotaoDeTecla }).first(where: { $0.acao.id == p[0] }), let mods = Tecla(texto: p[3] + "+x")?.mods,
         let e = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: mods, timestamp: 0, windowNumber: 0, context: nil, characters: p[2], charactersIgnoringModifiers: p[2], isARepeat: false, keyCode: UInt16(p[1])!) {
        b.ouvir(); let ouvindo = b.title; b.recebeu(e); saida = "\(ouvindo)|\(b.title)|\(atalhosJanela?.recado.stringValue ?? "")"
      }
    case "apertar":   // "código letra mods": the key in the app menu
      let p = q[1].split(separator: " ").map(String.init)
      if let mods = Tecla(texto: p[2] + "+x")?.mods, let e = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: mods, timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window?.windowNumber ?? 0, context: nil, characters: p[1], charactersIgnoringModifiers: p[1], isARepeat: false, keyCode: UInt16(p[0])!) {
        // the test copy is never the active app, and without an active window the menu cannot find the target: the action goes straight here
        let t = Tecla(e), i = (NSApp.mainMenu?.items ?? []).flatMap { $0.submenu?.items ?? [] }.first { !$0.keyEquivalent.isEmpty && $0.keyEquivalent == t?.paraMenu && $0.keyEquivalentModifierMask == t?.mods }
        saida = "\(i.flatMap { $0.action.map { a in NSApp.sendAction(a, to: self.responds(to: a) ? self : self.window, from: i) } } ?? false)"
      }
    case "boasvindas":   // abrir, ver (step and texts), clicar <button text>
      func todas(_ v: NSView) -> [NSView] { [v] + v.subviews.flatMap(todas) }
      if q[1] == "abrir" { abrirBoasVindas() } else if q[1] == "ajustes" {   // the button in Settings
        abrirAjustes(); (ajustesJanela?.window?.contentView).map(todas)?.compactMap { $0 as? BotaoComAcao }.first { $0.title == tr("Ver") }?.performClick(nil)
      } else if q[1].hasPrefix("clicar ") {
        if let b = boasVindas.flatMap({ todas($0).compactMap { $0 as? NSButton }.last { $0.title == String(q[1].dropFirst(7)) } }) { b.performClick(nil) } else { saida = "sem botao"; break }
      }
      saida = boasVindas.map { v in "passo \(v.passo) barra=\(window?.toolbar?.isVisible ?? false) " + todas(v).compactMap { ($0 as? NSButton)?.title ?? ($0 as? NSTextField)?.stringValue }.filter { !$0.isEmpty }.joined(separator: " | ") } ?? "fechada barra=\(window?.toolbar?.isVisible ?? false) \(web.url?.host ?? "")"
    case "fotojanela":   // draws Settings, Shortcuts or Guide off-screen
      if q[1] == "atalhos" { abrirAtalhos() } else if q[1] == "guia" { abrirGuia() } else { ajustesJanela = ajustesJanela ?? Ajustes(dono: self); ajustesJanela?.montar() }
      let j = q[1] == "atalhos" ? atalhosJanela?.window : q[1] == "guia" ? guiaJanela?.window : ajustesJanela?.window
      if let v = (j?.contentView as? NSScrollView)?.documentView {
        v.layoutSubtreeIfNeeded(); v.appearance = NSAppearance(named: .darkAqua)
        if let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) {
          v.effectiveAppearance.performAsCurrentDrawingAppearance {
            NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep); NSColor.windowBackgroundColor.setFill(); v.bounds.fill(); NSGraphicsContext.restoreGraphicsState()
            v.cacheDisplay(in: v.bounds, to: rep)
          }
          try? rep.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("janela-\(q[1]).png"))
        }
      }
    case "semgrito": saida = q[1].split(separator: "\n").map { SemIsca.semGrito(String($0)) }.joined(separator: "\n")
    case "aba", "mini":
      let v: NSView = q[0] == "mini" ? moldura : secoes
      let p = q[0] == "mini" ? NSPoint(x: 100, y: 60) : NSPoint(x: secoes.centro(Int(q[1]) ?? 0), y: secoes.bounds.midY)
      if let w = v.window, let e = NSEvent.mouseEvent(with: .rightMouseDown, location: v.convert(p, to: nil), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1) { menuDeTeste = nil; NSApp.sendEvent(e) } else { saida = "sem janela" }
    default: saida = "?"
    }
    try? saida.write(to: pasta.appendingPathComponent("menu-resposta.txt"), atomically: true, encoding: .utf8)
  }
}
private extension NSView { var vistasDentro: [NSView] { subviews.flatMap { [$0] + $0.vistasDentro } } }
