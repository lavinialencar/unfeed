// Unfeed: a calm way to watch YouTube on Mac. Native window (on macOS 26, Liquid Glass bar)
// with youtube.com underneath, restyled by web/style.css and with the rules of web/page.js
// (home = Subscriptions, no Shorts, recommendations next to comments). Build with ./build.sh.
// Not affiliated with YouTube or Google.
import AppKit
import Network
import WebKit

let SITE = "https://www.youtube.com"
let ABA_INICIAL = "/"   // opens in the first tab (Home)
let ABA_INSCRICOES = "/feed/subscriptions"
let INICIO = URL(string: SITE + ABA_INICIAL)!
// the Music tab is another site (YouTube Music): its "path" is already the full address
let ABA_MUSICA = "https://music.youtube.com/"
func enderecoDaAba(_ caminho: String) -> URL {
  URL(string: caminho.hasPrefix("https://") ? caminho : SITE + caminho)!
}
// Safari User-Agent: Google refuses login in a browser it does not recognize
let AGENTE = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Safari/605.1.15"

struct Secao { let nome: String; let simbolo: String; let caminho: String }
let SECOES: [Secao] = [
  // Home first, then order of use
  Secao(nome: "Início", simbolo: "inicio", caminho: "/"),
  Secao(nome: "Inscrições", simbolo: "inscricoes", caminho: "/feed/subscriptions"),
  Secao(nome: "Assistir mais tarde", simbolo: "maistarde", caminho: "/playlist?list=WL"),
  Secao(nome: "Playlists", simbolo: "playlists", caminho: "/feed/playlists"),
  Secao(nome: "Canais", simbolo: "canais", caminho: "/feed/channels"),
  Secao(nome: "Histórico", simbolo: "historico", caminho: "/feed/history"),
  Secao(nome: "Música", simbolo: "musica", caminho: ABA_MUSICA),
]

// hosts that open inside the app; the rest goes to the default browser
func hostDeDentro(_ host: String?) -> Bool {
  guard let h = host?.lowercased() else { return false }
  let dentro = ["youtube.com", "google.com", "google.com.br", "gstatic.com", "googleusercontent.com",
                "youtube-nocookie.com", "ytimg.com", "googlevideo.com", "gg.google.com"]
  return dentro.contains { h == $0 || h.hasSuffix("." + $0) }
}

// Address that came from a page link (description, comment, new window) only leaves the app if it is from the web
// or email. Without this filter, a link like youtube.com/redirect?q=file:///...app would open any Mac app
// or file without asking. Vulnerability pointed out by vinicius1209 (PR #1), fixed in 1.0.1.
func abrirForaDoApp(_ u: URL) {
  guard let esquema = u.scheme?.lowercased(), ["http", "https", "mailto"].contains(esquema) else { return }
  if esquema == "mailto" { if !Janela.testando { NSWorkspace.shared.open(u) } } else { Links.abrirNoNavegador([u]) }
}

func recurso(_ nome: String, _ ext: String) -> String {
  guard let u = Bundle.main.url(forResource: nome, withExtension: ext),
        let s = try? String(contentsOf: u, encoding: .utf8) else { return "" }
  return s
}

func textoDaPaginaJSON() -> String {
  let d = try! JSONSerialization.data(withJSONObject: textosDaPagina(), options: [.sortedKeys])
  return String(data: d, encoding: .utf8)!
}

func textoJS(_ s: String) -> String {
  let d = try! JSONSerialization.data(withJSONObject: [s], options: [])
  let a = String(data: d, encoding: .utf8)!
  return String(a.dropFirst().dropLast())
}

// invisible strip at the top to drag the window when the bar hides (cinema mode);
// double clicking it zooms, like the normal title bar
final class Alca: NSView {
  var aoMexer: (() -> Void)?
  override var mouseDownCanMoveWindow: Bool { true }
  override func mouseDown(with e: NSEvent) {
    if e.clickCount == 2 { window?.performZoom(nil) } else { window?.performDrag(with: e) }
  }
  override func updateTrackingAreas() {
    trackingAreas.forEach(removeTrackingArea)
    addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeInActiveApp, .inVisibleRect], owner: self))
  }
  override func mouseMoved(with e: NSEvent) { aoMexer?() }
  override func mouseEntered(with e: NSEvent) { aoMexer?() }
}

final class Ponte: NSObject, WKScriptMessageHandler {
  weak var dono: Janela?
  func userContentController(_ uc: WKUserContentController, didReceive m: WKScriptMessage) {
    // only the YouTube page itself gives orders to the app, never a frame inside it (ads, embeds) or another site
    let casa = m.frameInfo.securityOrigin.host.lowercased()
    guard m.frameInfo.isMainFrame, casa == "youtube.com" || casa.hasSuffix(".youtube.com") else { return }
    dono?.recebeu(m.body, de: m.webView)
  }
}

extension NSToolbarItem.Identifier {
  static let navegar = NSToolbarItem.Identifier("navegar")
  static let secoes = NSToolbarItem.Identifier("secoes")
  static let busca = NSToolbarItem.Identifier("busca")
  static let conta = NSToolbarItem.Identifier("conta")
  static let tema = NSToolbarItem.Identifier("tema")
  static let cinema = NSToolbarItem.Identifier("cinema")
}

final class Janela: NSWindowController, NSMenuDelegate, NSToolbarDelegate, WKNavigationDelegate, WKUIDelegate, NSWindowDelegate, NSSearchFieldDelegate {
  // one YouTube page per tab: switching tabs just changes which page is in view.
  // web is always the page of the tab in view.
  var web: WKWebView { didSet { if web !== oldValue { DispatchQueue.main.async { [weak self] in self?.atualizarSemRede() } } } }
  var paginas: [String: WKWebView] = [:]
  var abaAtual = ABA_INICIAL
  let conteudo = WKUserContentController()
  let fundo = NSView()
  // observers of each page, released along with it (previously they only grew)
  var olhos: [ObjectIdentifier: [NSKeyValueObservation]] = [:]
  // background pages that macOS closed to free memory: reload only when they return to view
  // tabs at rest and the player in waiting (Rest.swift)
  var descanso: DispatchWorkItem?, alivio: DispatchSourceMemoryPressure?
  var prontaEm: [ObjectIdentifier: Date] = [:], vistaEm: [String: Date] = [:]
  var reserva: WKWebView?, basePlayer = 0
  var caidas = Set<ObjectIdentifier>()
  let semRede = NSMapTable<WKWebView, NSURL>.weakToStrongObjects()   // pages that could not be reached, and what they were opening
  var telaSemRede: SemRede?, vigiaDeRede: NWPathMonitor?, relogioDeRede: Timer?
  var vendoVersao = false, ultimoErroDeRede = "-"
  var filaPre: [String] = []
  weak var carregandoPre: WKWebView?
  var comecouPre = false
  var relogioAtualizar: Timer?
  let navegar = NSSegmentedControl()
  let secoes = AbasDoTopo()
  var busca: NSSearchToolbarItem?
  var botaoTema: NSToolbarItem?
  var ajustesJanela: Ajustes?
  var guiaJanela: Guia?
  var atalhosJanela: JanelaDeAtalhos?
  var botaoCinema: NSToolbarItem?
  var botaoConta: NSMenuToolbarItem?
  let menuConta = NSMenu()
  var fotoContaURL = ""
  var fotoContaPedida = ""
  var cinema = false
  let ponte = Ponte()
  let alca = Alca()
  // single player, queue, subtitle and floating video
  var player: WKWebView?
  let conteudoPlayer = WKUserContentController()
  var moldura = MolduraMini(frame: .zero)
  var playerCheio = false
  var fila: [ItemFila] = Fila.carregar()
  let filaBotao = NSButton()
  var filaContada: Int?   //nil until the first count, so the button does not bounce on launch
  var popoverFila: NSPopover?
  let baixasBotao = NSButton()
  var popoverBaixas: NSPopover?
  var pedidoDeBaixa: PedidoDeBaixa?
  var botaoPiP: NSToolbarItem?
  var relogioTocando: Timer?
  var retomarPausado = false
  var emPiP = false
  var videoTocando = false   // the player says when it plays and when it pauses
  var maisTarde: DispatchWorkItem?
  var trocouConta = Date.distantPast, vezDoGrupo = 0
  var quedas: [ObjectIdentifier: [Date]] = [:]
  var vigiaCobertura: Timer?, vezesCoberta = 0
  var olhoDireito: Any?
  var janelaLista: NSPanel?   // these three, only in test mode
  var menuDeTeste: NSMenu?
  var copiadoNoTeste = ""
  var nomeNoTeste = ""
  var duracaoNoTeste = 0.34
  var crescendo = false
  var vezDaEspera = 0   // requested page from video: only the last wait counts
  var insistencias = 0
  var videoPedido: URL?
  var saindoPiPPorNos = false
  var boasVindas: BoasVindas?, primeiraVez = false

  static func porScript(_ uc: WKUserContentController, claro: Bool, player: Bool = false, parado: Bool = false) {
    uc.removeAllUserScripts()
    if chaveDeTeste("YT_PURO") != nil { return }   // speed test: plain YouTube, nothing of ours
    let semRec = UserDefaults.standard.bool(forKey: "semRecomendacoes")
    let semComent = UserDefaults.standard.bool(forKey: "semComentarios")
    let comShorts = UserDefaults.standard.bool(forKey: "comShorts")
    let fonte = "if (/(^|\\.)youtube\\.com$/.test(location.hostname) && location.hostname !== 'music.youtube.com') {\nconst TELA_CLARO = \(claro);\nconst TELA_PLAYER = \(player);\nconst TELA_PARADO = \(parado);\nconst TELA_PREFS = \(Janela.prefsJSON());\nconst TELA_SEM_REC = \(semRec);\nconst TELA_SEM_COMENT = \(semComent);\nconst TELA_COM_SHORTS = \(comShorts);\nconst TELA_GRUPOS = \(Janela.gruposJSON());\nconst TELA_MEMORIA = \(Janela.memoriaJSON());\nconst TELA_PALAVRAS = \(Janela.palavrasJSON());\nconst TELA_FILTROS = \(Janela.filtrosJSON());\nconst TELA_VISTOS = \(jsonDe(Janela.vistos));\nconst TELA_ESCONDIDOS = \(Janela.escondidosJSON());\nconst TELA_TEXTOS = \(textoDaPaginaJSON());\nconst TELA_CSS = \(textoJS(recurso("style", "css")));\n\(recurso("page", "js"))\n}"
    uc.addUserScript(WKUserScript(source: fonte, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    // on YouTube Music, Unfeed's style does not load (it would break their page): only the scrollbar is hidden,
    // like in the rest of the app. Scrolling still works via trackpad and mouse.
    let musica = """
      if (location.hostname === 'music.youtube.com') {
        const s = document.createElement('style');
        s.textContent = 'html, body, * { scrollbar-width: none !important; } ::-webkit-scrollbar { display: none !important; width: 0 !important; height: 0 !important; }';
        (document.head || document.documentElement).appendChild(s);
        // always the best quality YouTube Music allows for the account (video and audio)
        let ultimo = '';
        const melhor = () => {
          const p = document.getElementById('movie_player');
          if (!p || !p.getAvailableQualityLevels) return;
          const niveis = p.getAvailableQualityLevels() || [];
          const chave = (p.getVideoData && p.getVideoData().video_id) || '';
          if (!niveis.length || chave === ultimo) return;
          const alvo = ['hd1080', 'hd720', 'large', 'medium'].find((q) => niveis.includes(q)) || niveis[0];
          try { p.setPlaybackQualityRange(alvo, alvo); ultimo = chave; } catch (e) {}
        };
        document.addEventListener('playing', () => setTimeout(melhor, 400), true);
        ['play', 'pause'].forEach((t) => document.addEventListener(t, (e) => {
          if (/^(VIDEO|AUDIO)$/.test(e.target.tagName)) try { window.webkit.messageHandlers.tela.postMessage({ acao: 'tocou', tocando: t === 'play' }); } catch (x) {}
        }, true));
      }
      """
    uc.addUserScript(WKUserScript(source: musica, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    // test copy (YT_DEPURAR): all sound is muted, always, so it does not bother the user on Mac
    if chaveDeTeste("YT_DEPURAR") != nil {
      let mudo = """
        (function () {
          // volume locked at zero and mute locked on, so YouTube cannot bring the sound back
          const P = HTMLMediaElement.prototype;
          const dv = Object.getOwnPropertyDescriptor(P, 'volume'), dm = Object.getOwnPropertyDescriptor(P, 'muted');
          Object.defineProperty(P, 'volume', { configurable: true, get() { return dv.get.call(this); }, set() { dv.set.call(this, 0); } });
          Object.defineProperty(P, 'muted', { configurable: true, get() { return dm.get.call(this); }, set() { dm.set.call(this, true); } });
          const calar = (e) => { const m = e.target; if (m && 'muted' in m) { m.muted = true; m.volume = 0; } };
          ['loadstart', 'play', 'playing', 'loadedmetadata', 'volumechange'].forEach((t) => document.addEventListener(t, calar, true));
          setInterval(() => document.querySelectorAll('video, audio').forEach((m) => { m.muted = true; m.volume = 0; }), 250);
        })();
        """
      uc.addUserScript(WKUserScript(source: mudo, injectionTime: .atDocumentStart, forMainFrameOnly: false))
    }
  }

  var claro: Bool { UserDefaults.standard.bool(forKey: "temaClaro") }

  // all pages share the same script (style + page.js) and the same data (login, cookies)
  static func novaPagina(_ uc: WKUserContentController) -> WKWebView {
    let cfg = WKWebViewConfiguration()
    cfg.userContentController = uc
    Bloqueio.entrar(cfg)
    cfg.websiteDataStore = .default()
    // test copies only: every request goes through a local door, so a test can cut the connection for real
    if #available(macOS 14.0, *), let n = chaveDeTeste("YT_PORTA").flatMap(UInt16.init), let porta = NWEndpoint.Port(rawValue: n), cfg.websiteDataStore.proxyConfigurations.isEmpty {
      cfg.websiteDataStore.proxyConfigurations = [ProxyConfiguration(httpCONNECTProxy: .hostPort(host: "127.0.0.1", port: porta))]
    }
    cfg.preferences.isElementFullscreenEnabled = true
    cfg.mediaTypesRequiringUserActionForPlayback = []
    cfg.allowsAirPlayForMediaPlayback = true
    // floating video (Picture in Picture): on Mac, WebKit only allows this with the option enabled
    if cfg.preferences.responds(to: NSSelectorFromString("_setAllowsPictureInPictureMediaPlayback:")) {
      cfg.preferences.setValue(true, forKey: "allowsPictureInPictureMediaPlayback")
    }
    let v = Pagina(frame: .zero, configuration: cfg)
    semOclusao(v)
    v.customUserAgent = AGENTE
    v.allowsBackForwardNavigationGestures = true
    v.allowsMagnification = true
    if #available(macOS 13.3, *) { v.isInspectable = true }
    // interface zoom (⌘+ ⌘− ⌘0), saved between launches
    let zoomSalvo = UserDefaults.standard.double(forKey: "zoom")
    v.pageZoom = zoomSalvo > 0 ? zoomSalvo : 1
    v.setValue(false, forKey: "drawsBackground")
    return v
  }

  init() {
    Janela.porScript(conteudo, claro: UserDefaults.standard.bool(forKey: "temaClaro"))
    conteudo.add(ponte, name: "tela")
    Janela.porScript(conteudoPlayer, claro: UserDefaults.standard.bool(forKey: "temaClaro"), player: true)
    conteudoPlayer.add(ponte, name: "tela")
    web = Janela.novaPagina(conteudo)

    let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1440, height: 900),
                     styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                     backing: .buffered, defer: false)
    w.title = "Unfeed"
    w.titleVisibility = .hidden
    w.titlebarAppearsTransparent = true
    w.titlebarSeparatorStyle = .none
    w.toolbarStyle = .unified

    w.minSize = NSSize(width: 820, height: 560)
    // the page takes up everything; the handle stays on top: the empty glass bar lets clicks
    // pass through to the page, so without it the user cannot drag the window (neither with the bar nor in cinema mode)
    w.tabbingMode = .disallowed
    super.init(window: w)
    fundo.addSubview(alca)
    w.contentView = fundo
    w.delegate = self
    let janelaNova = !w.setFrameUsingName("JanelaBrisa")
    if janelaNova { w.center() }
    primeiraVez = Janela.devemAparecer(janelaNova: janelaNova)
    w.setFrameAutosaveName("JanelaBrisa")

    let barra = NSToolbar(identifier: "barra")
    barra.delegate = self
    barra.displayMode = .iconOnly
    barra.allowsUserCustomization = false
    barra.centeredItemIdentifiers = [.secoes]
    w.toolbar = barra

    ponte.dono = self
    // mouse on top only matters in cinema mode (shows controls), and at most every 0.15 s
    var ultimoMexer = Date.distantPast
    alca.aoMexer = { [weak self] in
      guard let self = self, self.cinema, Date().timeIntervalSince(ultimoMexer) > 0.15 else { return }
      ultimoMexer = Date()
      self.web.evaluateJavaScript("window.telaMostrarControles && window.telaMostrarControles()")
    }
    posicionarAlca()
    prepararPagina(web)
    paginas[ABA_INICIAL] = web
    mostrar(web)
    aplicarTemaNaJanela()
    // the answer comes later: by then a link from another app may already have opened something in front
    let inicio: WKWebView = web
    avisarIdiomaAoYouTube { if inicio.url == nil, !inicio.isLoading { inicio.load(URLRequest(url: INICIO)) } }
    // every 10 min, preloaded tabs sitting on their home page refresh in the background
    relogioAtualizar = Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { [weak self] _ in self?.atualizarAbasPorTras() }
    relogioAtualizar?.tolerance = 60
    filaBotao.bezelStyle = .texturedRounded
    filaBotao.image = icone("fila", tr("Fila"))
    filaBotao.target = self
    filaBotao.action = #selector(mostrarFila(_:))
    filaMudou()
    prepararBaixas()
    ligarAlivioDeMemoria()
    vigiarCliqueDireito()
    ligarDepuracao()
    retomarVideoDeAntes()
  }

  // ---------- pages per tab and preloading ----------
  func prepararPagina(_ v: WKWebView) {
    v.frame = fundo.bounds
    v.autoresizingMask = [.width, .height]
    if paginaDaMusica(v) { ajustarMolduraDaMusica() }
    v.navigationDelegate = self
    v.uiDelegate = self
    v.underPageBackgroundColor = corDeFundo
    v.appearance = aparenciaDaPagina(v)
    // background tabs stay transparent (not hidden): this way the browser keeps rendering
    // their page, and switching tabs already shows everything ready
    v.alphaValue = 0
    // new page enters below all others: transparent, it still receives clicks and scrolling if it stays in front
    fundo.addSubview(v, positioned: .below, relativeTo: nil)
    olhos[ObjectIdentifier(v)] = [
      v.observe(\.url, options: [.new]) { [weak self, weak v] _, _ in
        guard let self = self, let v = v, v === self.web else { return }
        self.marcarSecao()
      },
      v.observe(\.canGoBack) { [weak self, weak v] _, _ in if let self = self, v === self.web { self.atualizarSetas() } },
      v.observe(\.canGoForward) { [weak self, weak v] _, _ in if let self = self, v === self.web { self.atualizarSetas() } },
    ]
  }
  // the YouTube Music page stays below the glass bar, instead of underneath it
  var paginaMusica: WKWebView? { paginas[ABA_MUSICA] }
  func paginaDaMusica(_ v: WKWebView) -> Bool { v === paginaMusica }
  func ajustarMolduraDaMusica() {
    guard let v = paginaMusica, let w = window else { return }
    let barra = max(0, w.frame.height - w.contentLayoutRect.height)
    v.frame = NSRect(x: 0, y: 0, width: fundo.bounds.width, height: max(0, fundo.bounds.height - barra))
    v.autoresizingMask = [.width, .height]
  }
  func mostrar(_ v: WKWebView) {
    v.isHidden = false
    if caidas.remove(ObjectIdentifier(v)) != nil { v.reload() }   // macOS had closed its page to free memory
    carregarDeNovo(v)
    if let c = paginas.first(where: { $0.value === v })?.key { vistaEm[c] = Date() }
    marcarDescanso()
    // moves in front of other pages, but stays below the mini player
    fundo.addSubview(v, positioned: .below, relativeTo: moldura.superview != nil ? moldura : alca)
    let ordem = { (x: WKWebView) in SECOES.firstIndex { self.paginas[$0.caminho] === x } ?? 0 }
    let antes = v.alphaValue == 0 ? paginas.values.first { $0 !== v && $0.alphaValue > 0 } : nil
    for p in paginas.values where p !== v { p.alphaValue = 0 }
    v.alphaValue = 1
    if let a = antes { trocaDeAba(sai: a, entra: v, paraDireita: ordem(v) > ordem(a)) }
  }
  @discardableResult func criarPagina(_ caminho: String) -> WKWebView {
    if let v = paginas[caminho] { return v }
    let v = Janela.novaPagina(conteudo)
    paginas[caminho] = v
    prepararPagina(v)
    // the front page moves back to the front, but always below the mini (otherwise it swallows the click on the X)
    if web !== v { fundo.addSubview(web, positioned: .below, relativeTo: moldura.superview != nil ? moldura : alca) }
    v.load(URLRequest(url: enderecoDaAba(caminho)))
    return v
  }
  // Off: only loads on click. Main: the first 4 tabs. All: all visible tabs.
  var modoPre: String { UserDefaults.standard.string(forKey: "preCarregar") ?? "desligado" }
  var abasParaPreCarregar: [String] {
    let visiveis = abasVisiveis.map { $0.caminho }
    switch modoPre {
    case "todas": return visiveis
    case "desligado": return [ABA_INICIAL]
    default: return visiveis.filter { Array(SECOES.prefix(4)).map { $0.caminho }.contains($0) }
    }
  }
  func comecarPreCarregamento() {
    filaPre = abasParaPreCarregar.filter { paginas[$0] == nil }
    if carregandoPre == nil { proximaPre() }
  }
  // one at a time: the next one only starts when the previous one finishes (or after 15 s)
  func proximaPre() {
    // short of memory: only one more tab loads ahead, the others when clicked. In real trouble, none
    let aperto = Janela.apertoDeMemoria
    if aperto >= 4 || (aperto > 1 && paginas.count > 1) { filaPre = [] }
    while let c = filaPre.first {
      filaPre.removeFirst()
      if paginas[c] == nil {
        let v = criarPagina(c)
        carregandoPre = v
        DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self, weak v] in
          if let self = self, let v = v, self.carregandoPre === v { self.carregandoPre = nil; self.proximaPre() }
        }
        return
      }
    }
    carregandoPre = nil
  }
  @objc func escolherPre(_ m: NSMenuItem) {
    guard let modo = m.representedObject as? String else { return }
    UserDefaults.standard.set(modo, forKey: "preCarregar")
    // frees the memory of tabs that left the list (except the one in view)
    let manter = Set(abasParaPreCarregar + [abaAtual, ABA_INICIAL])
    for (c, v) in paginas where !manter.contains(c) {
      guard c == ABA_MUSICA else { descartarPagina(c, v); continue }
      v.evaluateJavaScript("[...document.querySelectorAll('video,audio')].some(m => !m.paused)") { [weak self, weak v] r, _ in   // a song playing is not idle memory
        if let self = self, let v = v, (r as? Bool) != true, v !== self.web, self.paginas[c] === v { self.descartarPagina(c, v) }
      }
    }
    comecarPreCarregamento()
  }
  func descartarPagina(_ caminho: String, _ v: WKWebView) {
    v.navigationDelegate = nil; v.uiDelegate = nil
    v.stopLoading(); v.setAllMediaPlaybackSuspended(true)
    v.removeFromSuperview()
    vistaEm[caminho] = nil
    if carregandoPre === v { carregandoPre = nil; DispatchQueue.main.async { [weak self] in self?.proximaPre() } }
    olhos[ObjectIdentifier(v)] = nil
    prontaEm[ObjectIdentifier(v)] = nil
    caidas.remove(ObjectIdentifier(v))
    paginas[caminho] = nil
  }
  func atualizarAbasPorTras() {
    // one tab per turn, the oldest: reloading all of them at once froze the Mac for a while
    guard Janela.apertoDeMemoria == 1, (NSApp.isActive && window?.isVisible == true) || Janela.testando else { return }   // window closed: nobody is waiting for news
    let velhas = paginas.filter { c, v in v !== web && c != abaAtual && caminhoDe(v) == c && !v.isLoading && !caidas.contains(ObjectIdentifier(v)) && c != ABA_MUSICA }
    guard let v = velhas.values.min(by: { (prontaEm[ObjectIdentifier($0)] ?? .distantPast) < (prontaEm[ObjectIdentifier($1)] ?? .distantPast) }) else { return }
    v.isHidden = false
    v.reload()
  }
  func caminhoDe(_ v: WKWebView) -> String? {
    guard let u = v.url else { return nil }
    return u.path + (u.query.map { "?" + $0 } ?? "")
  }
  func pausarVideos(_ v: WKWebView) {
    v.evaluateJavaScript("(function(){var p=document.getElementById('movie_player');if(p&&p.pauseVideo)p.pauseVideo();document.querySelectorAll('video').forEach(function(x){if(!x.paused)x.pause();});})()")
  }
  required init?(coder: NSCoder) { fatalError() }

  // ---------- toolbar (macOS 26 draws each group in glass) ----------
  func toolbarDefaultItemIdentifiers(_ t: NSToolbar) -> [NSToolbarItem.Identifier] {
    [.navegar, .flexibleSpace, .secoes, .flexibleSpace, .fila, .pip, .busca, .conta]
  }
  func toolbarAllowedItemIdentifiers(_ t: NSToolbar) -> [NSToolbarItem.Identifier] { toolbarDefaultItemIdentifiers(t) + [.baixas] }

  func toolbar(_ t: NSToolbar, itemForItemIdentifier id: NSToolbarItem.Identifier, willBeInsertedIntoToolbar: Bool) -> NSToolbarItem? {
    switch id {
    case .navegar:
      navegar.segmentCount = 2
      navegar.trackingMode = .momentary
      navegar.segmentStyle = .separated
      navegar.setImage(NSImage(systemSymbolName: "chevron.left", accessibilityDescription: "Voltar"), forSegment: 0)
      navegar.setImage(NSImage(systemSymbolName: "chevron.right", accessibilityDescription: "Avançar"), forSegment: 1)
      navegar.setToolTip(tr("Voltar"), forSegment: 0)
      navegar.setToolTip(tr("Avançar"), forSegment: 1)
      navegar.target = self
      navegar.action = #selector(clicouNavegar(_:))
      let item = NSToolbarItem(itemIdentifier: id)
      item.view = navegar
      item.label = tr("Navegar")
      atualizarSetas()
      return item
    case .secoes:
      secoes.trackingMode = .selectOne
      secoes.segmentStyle = .automatic
      secoes.target = self
      secoes.action = #selector(clicouSecao(_:))
      montarAbas()
      let item = NSToolbarItem(itemIdentifier: id)
      item.view = secoes
      item.label = tr("Seções")
      return item
    case .busca:
      let item = NSSearchToolbarItem(itemIdentifier: id)
      item.searchField.placeholderString = tr("Buscar no YouTube")
      item.searchField.sendsWholeSearchString = true
      item.searchField.target = self
      item.searchField.action = #selector(buscou(_:))
      item.preferredWidthForSearchField = 260
      busca = item
      return item
    case .cinema:
      let item = NSToolbarItem(itemIdentifier: id)
      item.label = tr("Modo cinema")
      item.toolTip = tr("Modo cinema: só o vídeo na janela (⌘⇧C)")
      item.image = NSImage(systemSymbolName: "tv", accessibilityDescription: "Modo cinema")
      item.target = self
      item.action = #selector(alternarCinema)
      item.isBordered = true
      item.autovalidates = false
      botaoCinema = item
      item.isEnabled = web.url?.path == "/watch"
      return item
    case .fila:
      let item = NSToolbarItem(itemIdentifier: id)
      item.label = tr("Fila")
      item.view = filaBotao
      return item
    case .baixas:
      let item = NSToolbarItem(itemIdentifier: id)
      item.label = tr("Downloads")
      item.view = baixasBotao
      return item
    case .pip:
      let item = NSToolbarItem(itemIdentifier: id)
      item.label = tr("Vídeo flutuante")
      item.toolTip = tr("Vídeo flutuante: por cima dos outros apps")
      item.image = icone("pip", tr("Vídeo flutuante"))
      item.target = self
      item.action = #selector(alternarPiP)
      item.isBordered = true
      item.autovalidates = false
      botaoPiP = item
      item.isEnabled = player != nil
      return item
    case .tema:
      let item = NSToolbarItem(itemIdentifier: id)
      item.label = tr("Tema")
      item.toolTip = tr("Alternar modo claro e escuro")
      item.target = self
      item.action = #selector(alternarTema)
      item.isBordered = true
      botaoTema = item
      atualizarIconeTema()
      return item
    case .conta:
      let item = NSMenuToolbarItem(itemIdentifier: id)
      item.label = tr("Conta")
      item.showsIndicator = false
      menuConta.delegate = self
      item.menu = menuConta
      botaoConta = item
      // the last saved photo appears instantly; the page confirms later
      if let d = UserDefaults.standard.data(forKey: "fotoConta"), let img = NSImage(data: d) {
        item.image = Janela.redonda(img)
      } else {
        item.image = icone("conta", "Conta")
      }
      return item
    default:
      return nil
    }
  }

  // ---------- interface zoom ----------
  @objc func aumentarZoom() { mudarZoom(web.pageZoom + 0.1) }
  @objc func diminuirZoom() { mudarZoom(web.pageZoom - 0.1) }
  @objc func zoomNormal() { mudarZoom(1) }
  func mudarZoom(_ z: CGFloat) {
    let novo = (min(2.0, max(0.5, z)) * 10).rounded() / 10
    for v in todasPaginas { v.pageZoom = novo }
    UserDefaults.standard.set(Double(novo), forKey: "zoom")
    avisarAlturaDaBarra()
  }

  // ---------- changing menus: account (with app settings) and tabs ----------
  func menuNeedsUpdate(_ menu: NSMenu) {
    if menu === menuConta { montarMenuConta() }
    else if menu.identifier?.rawValue == "abas" { menu.removeAllItems(); itensDeAbas().forEach(menu.addItem) }
  }
  func montarMenuConta() {
    let m = menuConta
    m.removeAllItems()
    func add(_ t: String, _ a: Selector, _ simbolo: String? = nil) {
      let i = NSMenuItem(title: t, action: a, keyEquivalent: ""); i.target = self
      if let s = simbolo { i.image = icone(s, tamanho: 18) }
      m.addItem(i)
    }
    func sub(_ t: String, _ simbolo: String, _ itens: [NSMenuItem]) {
      let raiz = NSMenuItem(title: t, action: nil, keyEquivalent: "")
      raiz.image = icone(simbolo, tamanho: 18)
      let sm = NSMenu(title: t); itens.forEach(sm.addItem); raiz.submenu = sm
      m.addItem(raiz)
    }
    // YouTube account
    let titulo = NSMenuItem(title: tr("Conta do YouTube"), action: nil, keyEquivalent: ""); titulo.isEnabled = false
    m.addItem(titulo)
    add(tr("Entrar na conta do Google"), #selector(entrar), "entrar")
    add(tr("Trocar de conta"), #selector(trocarConta), "trocar")
    add(tr("Notificações"), #selector(notificacoes), "sino")
    add(tr("Configurações do YouTube"), #selector(configuracoes), "youtube")
    add(tr("Sair da conta"), #selector(sairDaConta), "sair")
    m.addItem(.separator())
    // app settings
    sub(tr("Abas na barra"), "lista", itensDeAbas() + [.separator()] + itensEstiloAbas())
    let escuro = NSMenuItem(title: tr("Escuro"), action: #selector(escolherTema(_:)), keyEquivalent: ""); escuro.tag = 0
    let clarinho = NSMenuItem(title: tr("Claro"), action: #selector(escolherTema(_:)), keyEquivalent: ""); clarinho.tag = 1
    for i in [escuro, clarinho] { i.target = self; i.state = (i.tag == 1) == claro ? .on : .off }
    sub(tr("Tema"), "tema", [escuro, clarinho])
    let auto = NSMenuItem(title: tr("Automático (do Mac)"), action: #selector(escolherIdioma(_:)), keyEquivalent: "")
    auto.representedObject = "auto"
    let idiomas = [auto, .separator()] + Idioma.allCases.map { i -> NSMenuItem in
      let item = NSMenuItem(title: i.nome, action: #selector(escolherIdioma(_:)), keyEquivalent: "")
      item.representedObject = i.rawValue
      return item
    }
    for i in idiomas where !i.isSeparatorItem {
      i.target = self
      i.state = (i.representedObject as? String) == escolhaDeIdioma ? .on : .off
    }
    sub(tr("Idioma"), "idioma", idiomas)
    m.addItem(.separator())
    add("Ajustes do app…", #selector(abrirAjustes), "ajustes")
  }
  // "Up next" column on the video page: can be hidden to leave only the player and comments
  var semRecomendacoes: Bool { UserDefaults.standard.bool(forKey: "semRecomendacoes") }
  @objc func alternarRecomendacoes() {
    let sem = !semRecomendacoes
    UserDefaults.standard.set(sem, forKey: "semRecomendacoes")
    atualizarScripts(claro: claro)
    for v in todasPaginas { v.evaluateJavaScript("window.telaRecomendacoes && window.telaRecomendacoes(\(!sem))") }
  }
  // ---------- language ----------
  @objc func escolherIdioma(_ m: NSMenuItem) {
    guard let escolha = m.representedObject as? String, escolha != escolhaDeIdioma else { return }
    if escolha == "auto" {
      UserDefaults.standard.removeObject(forKey: "idioma")
      UserDefaults.standard.removeObject(forKey: "AppleLanguages")
    } else {
      UserDefaults.standard.set(escolha, forKey: "idioma")
      // text from macOS itself (Window menu, About panel) updates on the next app launch
      UserDefaults.standard.set([["pt": "pt-BR", "zh": "zh-Hans"][escolha] ?? escolha], forKey: "AppleLanguages")
    }
    aplicarIdioma()
  }
  // YouTube saves its interface language in the PREF cookie (hl=...). With a manually chosen language,
  // Unfeed writes the same thing there, so YouTube and YouTube Music buttons and labels follow the app.
  // In Automatic, removes hl: YouTube goes back to following the Mac or account language.
  // Text written by people (description, comments) remains as it was written.
  func codigoDoYouTube() -> String? {
    guard let escolhido = Idioma(rawValue: escolhaDeIdioma) else { return nil }
    switch escolhido {
    case .pt: return "pt"
    case .en: return Locale.current.region?.identifier == "GB" ? "en-GB" : "en"
    case .es: return Locale.current.region?.identifier == "ES" ? "es" : "es-419"
    case .ja: return "ja"
    case .zh: return "zh-CN"
    case .zhHant: return "zh-TW"
    case .fr: return Locale.current.region?.identifier == "CA" ? "fr-CA" : "fr"
    case .de, .it, .ko: return escolhido.rawValue
    }
  }
  func avisarIdiomaAoYouTube(_ depois: @escaping () -> Void) {
    let loja = WKWebsiteDataStore.default().httpCookieStore
    loja.getAllCookies { [weak self] cookies in
      guard let self = self else { return }
      let atual = cookies.first { $0.name == "PREF" && $0.domain.hasSuffix("youtube.com") }
      var partes = (atual?.value ?? "").split(separator: "&").map(String.init).filter { !$0.isEmpty && !$0.hasPrefix("hl=") }
      if let hl = self.codigoDoYouTube() { partes.append("hl=" + hl) }
      let valor = partes.joined(separator: "&")
      if (atual?.value ?? "") == valor { DispatchQueue.main.async(execute: depois); return }
      guard let novo = HTTPCookie(properties: [
        .domain: ".youtube.com", .path: "/", .name: "PREF", .value: valor, .secure: "TRUE",
        .expires: Date(timeIntervalSinceNow: 60 * 60 * 24 * 365 * 2),
      ]) else { DispatchQueue.main.async(execute: depois); return }
      loja.setCookie(novo) { DispatchQueue.main.async(execute: depois) }
    }
  }
  func aplicarIdioma() {
    atualizarScripts(claro: claro)
    let js = "window.telaIdioma && window.telaIdioma(\(textoDaPaginaJSON()))"
    for v in todasPaginas { v.evaluateJavaScript(js) }
    montarAbas()
    navegar.setToolTip(tr("Voltar"), forSegment: 0)
    navegar.setToolTip(tr("Avançar"), forSegment: 1)
    busca?.searchField.placeholderString = tr("Buscar no YouTube")
    botaoCinema?.label = tr("Modo cinema")
    botaoCinema?.toolTip = tr("Modo cinema: só o vídeo na janela (⌘⇧C)")
    botaoTema?.label = tr("Tema")
    botaoTema?.toolTip = tr("Alternar modo claro e escuro")
    botaoConta?.label = tr("Conta")
    (NSApp.delegate as? Delegado)?.montarMenu()
    avisarIdiomaAoYouTube { [weak self] in
      guard let self = self else { return }
      self.recarregarAbas()
    }
  }
  @objc func escolherTema(_ m: NSMenuItem) { if (m.tag == 1) != claro { alternarTema() } }

  // ---------- account photo on the corner button ----------
  static func redonda(_ img: NSImage, lado: CGFloat = 22) -> NSImage {
    let r = NSImage(size: NSSize(width: lado, height: lado), flipped: false) { ret in
      NSBezierPath(ovalIn: ret).addClip()
      img.draw(in: ret, from: .zero, operation: .sourceOver, fraction: 1)
      return true
    }
    r.isTemplate = false
    return r
  }
  // the photo comes from the page itself: data from the YouTube header account button (hidden in the app)
  func atualizarFotoConta() {
    let js = """
      (function(){var r=document.querySelector('ytd-topbar-menu-button-renderer');var t=r&&r.data&&r.data.avatar&&r.data.avatar.thumbnails;
      if(t&&t.length)return t[t.length-1].url;var i=document.querySelector('#avatar-btn img');if(i&&i.src)return i.src;
      return document.querySelector('ytd-masthead a[href*="ServiceLogin"], #buttons a[href*="ServiceLogin"]')?'SAIU':'';})()
      """
    web.evaluateJavaScript(js) { [weak self] r, _ in
      guard let self = self, var url = r as? String, !url.isEmpty else { return }
      if url == "SAIU" {   // no account: reverts to the default icon
        let tinha = UserDefaults.standard.data(forKey: "fotoConta") != nil || !self.fotoContaPedida.isEmpty   // its photo may never have arrived
        self.fotoContaURL = ""; self.fotoContaPedida = ""
        UserDefaults.standard.removeObject(forKey: "fotoConta")
        if tinha { self.recarregarAbasSemConta() }   // signed out: the other tabs still showed the account that left
        self.botaoConta?.image = icone("conta", "Conta")
        return
      }
      if url.hasPrefix("//") { url = "https:" + url }
      guard url != self.fotoContaURL, let u = URL(string: url) else { return }
      self.fotoContaPedida = url
      // the photo is only marked as downloaded after it arrives: if the network fails, the next page tries again
      URLSession.shared.dataTask(with: u) { [weak self] d, resp, _ in
        guard let d = d, (resp as? HTTPURLResponse)?.statusCode == 200, let img = NSImage(data: d) else { return }
        DispatchQueue.main.async {
          guard let self = self, self.fotoContaPedida == url else { return }   // the account changed while this one was on its way
          // same photo in another size is the same account
          let foto = { (s: String) in s.components(separatedBy: "=s")[0] }
          let outra = !self.fotoContaURL.isEmpty && foto(self.fotoContaURL) != foto(url) && Date().timeIntervalSince(self.trocouConta) > 60
          if UserDefaults.standard.data(forKey: "fotoConta") == nil || outra { self.trocouConta = Date(); self.recarregarAbasSemConta() }
          self.fotoContaURL = url
          self.botaoConta?.image = Janela.redonda(img)
          UserDefaults.standard.set(d, forKey: "fotoConta")
        }
      }.resume()
    }
  }

  // ---------- cinema mode: only the video in the window ----------
  @objc func alternarCinema() { cinema ? sairCinema() : entrarCinema() }
  func entrarCinema() {
    guard web.url?.path == "/watch", let w = window else { return }
    let pagina = web
    pagina.evaluateJavaScript("window.telaCinema ? window.telaCinema(true) : false") { [weak self] r, _ in
      guard let self = self, (r as? Bool) == true else { return }
      // switched tabs while the page was responding: undo there and do not hide the bar in the new tab
      guard pagina === self.web else { pagina.evaluateJavaScript("window.telaCinema && window.telaCinema(false)"); return }
      self.cinema = true
      w.toolbar?.isVisible = false
      self.posicionarAlca()
      self.avisarAlturaDaBarra()
      w.makeFirstResponder(self.web)
    }
  }
  func sairCinema() {
    cinema = false
    window?.toolbar?.isVisible = true
    posicionarAlca()
    botoesDaJanela(ver: true)
    web.evaluateJavaScript("window.telaCinema && window.telaCinema(false)")
    avisarAlturaDaBarra()
  }
  func posicionarAlca() {
    guard let w = window, let v = w.contentView else { return }
    let barra = max(0, w.frame.height - w.contentLayoutRect.height)
    let altura = cinema ? 38 : max(38, barra)
    alca.frame = NSRect(x: 0, y: v.bounds.height - altura, width: v.bounds.width, height: altura)
    alca.autoresizingMask = [.width, .minYMargin]
    ajustarMolduraDaMusica()
  }
  func botoesDaJanela(ver: Bool) {
    for b in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
      guard let v = window?.standardWindowButton(b) else { continue }
      NSAnimationContext.runAnimationGroup { c in c.duration = 0.3; v.animator().alphaValue = ver ? 1 : 0 }
    }
  }
  // page warnings (page.js): exit cinema, full screen, show/hide controls
  func recebeu(_ corpo: Any, de origem: WKWebView?) {
    guard let d = corpo as? [String: Any], let acao = d["acao"] as? String else { return }
    if recebeuLavs(acao, d, de: origem) { return }
    guard origem == nil || origem === web else { return }
    switch acao {
    case "sairCinema": if cinema { sairCinema() }
    case "telaCheia": window?.toggleFullScreen(nil)
    case "controles": if cinema { botoesDaJanela(ver: (d["ver"] as? Bool) ?? true) }
    default: break
    }
  }

  // ---------- light / dark theme ----------
  @objc func alternarTema() {
    let novo = !claro
    UserDefaults.standard.set(novo, forKey: "temaClaro")
    atualizarScripts(claro: novo)
    for v in todasPaginas { v.evaluateJavaScript("window.telaTema && window.telaTema(\(novo))") }
    aplicarTemaNaJanela()
    atualizarIconeTema()
  }
  var corDeFundo: NSColor { claro ? NSColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1) : NSColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 1) }
  func aplicarTemaNaJanela() {
    let escura = !claro || abaAtual == ABA_MUSICA
    window?.appearance = NSAppearance(named: escura ? .darkAqua : .aqua)
    window?.backgroundColor = abaAtual == ABA_MUSICA ? .black : corDeFundo
    for v in todasPaginas {
      v.underPageBackgroundColor = corDeFundo
      v.appearance = aparenciaDaPagina(v)
    }
  }
  // Each page has a locked theme: Music is always dark, YouTube pages use the chosen theme.
  // Without this, pages inherited the window's dark mode when the Music tab came into view, and some YouTube
  // texts (channel name, "Subscribed" button) got the light color of the dark theme in the light theme.
  func aparenciaDaPagina(_ v: WKWebView) -> NSAppearance? {
    NSAppearance(named: (paginaDaMusica(v) || !claro) ? .darkAqua : .aqua)
  }
  func atualizarIconeTema() {
    //shows what the click will do: moon in light mode (goes to dark), sun in dark mode (goes to light)
    botaoTema?.image = NSImage(systemSymbolName: claro ? "moon.fill" : "sun.max.fill", accessibilityDescription: "Tema")
  }

  func atualizarSetas() {
    navegar.setEnabled(web.canGoBack || (player != nil && web === player), forSegment: 0)
    navegar.setEnabled(web.canGoForward, forSegment: 1)
  }

  func marcarSecao() {
    if let u = web.url {   // a tab opened just now has no address yet, but it is already the current one
      botaoCinema?.isEnabled = u.path == "/watch"
      if cinema && u.path != "/watch" { sairCinema() }
    }
    secoes.selectedSegment = (player != nil && web === player) ? -1 : (abasVisiveis.firstIndex(where: { $0.caminho == abaAtual }) ?? -1)
    //like YouTube: the active tab has a filled icon, the others are outlined
    if estiloDasAbas != "texto" {
      for (i, s) in abasVisiveis.enumerated() where i < secoes.segmentCount {
        secoes.setImage(icone(s.simbolo, tr(s.nome), cheio: i == secoes.selectedSegment), forSegment: i)
      }
    }
  }

  // ---------- actions ----------
  @objc func clicouNavegar(_ s: NSSegmentedControl) { s.selectedSegment == 0 ? voltar() : avancar() }
  @objc func voltar() {
    if let p = player, web === p, !p.canGoBack || p.backForwardList.backList.count <= basePlayer { encolherPlayer(); return }
    web.goBack()
  }
  @objc func avancar() { web.goForward() }
  @objc func recarregar() { web.reload() }
  @objc func clicouSecao(_ s: NSSegmentedControl) {
    let abas = abasVisiveis
    guard abas.indices.contains(s.selectedSegment) else { return }
    navegarAba(abas[s.selectedSegment].caminho)
  }
  //View menu: the numbers follow the full list (⌘1 Subscriptions, ⌘2 Watch Later...)
  @objc func irParaSecao(_ m: NSMenuItem) {
    guard SECOES.indices.contains(m.tag) else { return }
    navegarAba(SECOES[m.tag].caminho)
  }
  //each tab has its own page: switching tabs only shows its page (already loaded, if preloaded).
  // clicking the current tab goes back to its home page, from within the site (telaNavegar in page.js).
  func navegarAba(_ caminho: String) {
    if cinema { sairCinema() }
    //large player in view: it moves to the corner and keeps playing
    if let p = player, web === p {
      encolherPlayer()
      if caminho == abaAtual { voltarSePassageira(web, caminho); return }
    }
    if caminho == abaAtual { voltarAoInicioDaAba(web, caminho); return }
    if abaAtual != ABA_MUSICA && web !== player { pausarVideos(web) }
    let v = paginas[caminho] ?? criarPagina(caminho)
    voltarSePassageira(v, caminho)
    if caidas.remove(ObjectIdentifier(v)) != nil { v.reload() }
    abaAtual = caminho
    web = v
    mostrar(v)
    aplicarTemaNaJanela()
    atualizarSetas()
    marcarSecao()
    avisarAlturaDaBarra(forcar: true, em: v)
    window?.makeFirstResponder(v)
  }
  func voltarAoInicioDaAba(_ v: WKWebView, _ caminho: String) {
    guard let host = v.url?.host?.lowercased(), host == "youtube.com" || host.hasSuffix(".youtube.com") else {
      v.load(URLRequest(url: enderecoDaAba(caminho))); return
    }
    // YouTube Music has no script of ours: its own Home button changes the page without stopping the song
    let js = caminho == ABA_MUSICA
      ? "const b = document.querySelector('ytmusic-guide-entry-renderer a[href=\"/\"], ytmusic-pivot-bar-item-renderer[tab-id=\"FEmusic_home\"], ytmusic-nav-bar a[href=\"/\"]'); if (!b) return false; b.click(); return true"
      : "return window.telaNavegar ? await window.telaNavegar(c) : false"
    v.callAsyncJavaScript(js, arguments: ["c": caminho], in: nil, in: .page) { [weak v] r in
      if case .success(let ok) = r, (ok as? Bool) == true { return }
      v?.load(URLRequest(url: enderecoDaAba(caminho)))
    }
  }

  // ---------- tabs on the bar: Subscriptions always; the others can be hidden (saved) ----------
  var abasOcultas: [String] { UserDefaults.standard.stringArray(forKey: "abasOcultas") ?? [] }
  var abasVisiveis: [Secao] { SECOES.filter { $0.caminho == ABA_INICIAL || !abasOcultas.contains($0.caminho) } }
  func montarAbas() {
    let abas = abasVisiveis
    secoes.segmentCount = abas.count
    //icon only (default), icon and text, or text only; the name appears on hover
    let estilo = estiloDasAbas
    for (i, s) in abas.enumerated() {
      secoes.setImage(estilo == "texto" ? nil : icone(s.simbolo, tr(s.nome)), forSegment: i)
      secoes.setImageScaling(.scaleNone, forSegment: i)
      secoes.setLabel(estilo == "icone" ? "" : tr(s.nome), forSegment: i)
      secoes.setToolTip(tr(s.nome), forSegment: i)
      secoes.setWidth(estilo == "icone" ? 44 : 0, forSegment: i)
    }
    secoes.invalidateIntrinsicContentSize()
    secoes.sizeToFit()
    marcarSecao()
  }
  @objc func alternarAba(_ m: NSMenuItem) {
    guard let caminho = m.representedObject as? String else { return }
    var ocultas = abasOcultas
    if let i = ocultas.firstIndex(of: caminho) { ocultas.remove(at: i) } else { ocultas.append(caminho) }
    UserDefaults.standard.set(ocultas, forKey: "abasOcultas")
    if ocultas.contains(abaAtual) { navegarAba(ABA_INICIAL) }   //hid the active tab: goes to Subscriptions
    // a hidden tab has no reason to keep hundreds of MB alive and reload every now and then
    if ocultas.contains(caminho), let v = paginas[caminho], v !== web { descartarPagina(caminho, v) }
    montarAbas()
    if comecouPre { comecarPreCarregamento() }
  }
  func itensDeAbas() -> [NSMenuItem] {
    SECOES.map { s in
      let i = NSMenuItem(title: tr(s.nome), action: #selector(alternarAba(_:)), keyEquivalent: "")
      i.target = self
      i.representedObject = s.caminho
      i.image = icone(s.simbolo, tamanho: 18)
      let fixa = s.caminho == ABA_INICIAL
      i.state = fixa || !abasOcultas.contains(s.caminho) ? .on : .off
      if fixa { i.action = nil; i.toolTip = tr("Inscrições fica sempre na barra") }
      return i
    }
  }
  //the View > Tabs on Bar menu is built upon opening to show the current state
  func menuDeAbas() -> NSMenu {
    let m = NSMenu(title: tr("Abas na Barra"))
    m.identifier = NSUserInterfaceItemIdentifier("abas")
    m.delegate = self
    return m
  }
  func abrir(_ endereco: String) {
    guard let u = URL(string: endereco) else { return }
    // Google and Music pages never open over the video
    if player != nil, web === player, !["www.youtube.com", "youtube.com"].contains(u.host?.lowercased() ?? "") { encolherPlayer() }
    // the Music tab is another site: YouTube pages open on Home and the song goes on
    if web !== player, abaAtual == ABA_MUSICA, u.host?.lowercased() != "music.youtube.com" { navegarAba(ABA_INICIAL) }
    web.load(URLRequest(url: u))
  }
  @objc func buscou(_ campo: NSSearchField) {
    let t = campo.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !t.isEmpty, let q = t.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
    let termo = q.replacingOccurrences(of: "&", with: "%26").replacingOccurrences(of: "+", with: "%2B")
    abrir(abaAtual == ABA_MUSICA ? ABA_MUSICA + "search?q=" + termo : SITE + "/results?search_query=" + termo)
    window?.makeFirstResponder(web)
  }
  @objc func focarBusca() {
    guard let b = busca else { return }
    b.beginSearchInteraction()
  }
  @objc func entrar() {
    // signing in ends on Subscriptions, so it happens in that tab
    if player != nil, web === player { encolherPlayer() }
    if abaAtual != ABA_INSCRICOES { navegarAba(ABA_INSCRICOES) }
    abrir("https://accounts.google.com/ServiceLogin?service=youtube&continue=" + "https://www.youtube.com/signin?action_handle_signin=true&next=%2Ffeed%2Fsubscriptions".addingPercentEncoding(withAllowedCharacters: .alphanumerics)!)
  }
  // just signed in: the tabs loaded without the account load again, one after the other
  func recarregarAbasSemConta() {
    trocarReserva()
    recarregarAbas(menosAFrente: true)
  }
  // The one in view now, the others one by one: all together they froze the Mac for a while.
  // Music only reloads if in view, to avoid cutting what is playing in the background
  func recarregarAbas(menosAFrente: Bool = false) {
    if !menosAFrente, web !== player { web.reload() }   // the video in view is never cut
    let resto = paginas.filter { c, v in v !== web && c != ABA_MUSICA }.values.sorted { a, _ in a === paginas[abaAtual] }
    for (i, v) in resto.enumerated() {
      DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 1.5 + (menosAFrente ? 0 : 1)) { [weak self, weak v] in
        guard let self = self, let v = v, self.paginas.values.contains(where: { $0 === v }) else { return }
        self.caidas.remove(ObjectIdentifier(v)); v.isHidden = false; v.reload()
      }
    }
  }
  @objc func trocarConta() { abrir(SITE + "/channel_switcher") }
  //for the large video, the panel opens on its page, which is the one in view
  @objc func notificacoes() {
    let v: WKWebView = playerCheio ? (player ?? web) : web
    v.evaluateJavaScript("window.telaNotificacoes ? window.telaNotificacoes() : false") { [weak self] r, _ in
      if (r as? Bool) != true { self?.avisarNaPagina(tr("Entre na conta do Google pra ver as notificações"), v) }
    }
  }
  @objc func configuracoes() { abrir(SITE + "/account") }
  @objc func sairDaConta() { abrir(SITE + "/logout") }

  // ---------- bar height for CSS ----------
  var ultimoAviso = ""
  //force: new page (doesn't have the style yet). Without force, only sends if the value changed:
  //resizing the window calls this every pixel and each call crosses over to the page process
  func avisarAlturaDaBarra(forcar: Bool = false, em so: WKWebView? = nil) {
    guard let w = window else { return }
    let altura = max(0, w.frame.height - w.contentLayoutRect.height) / max(0.3, web.pageZoom)
    //grid columns by width: cards of at least 380 px, 40 px gap, 56 px margin on each side,
    //1 to 6 columns. With zoom, the calculation is in page px.
    let largura = web.bounds.width / max(0.3, web.pageZoom)
    let colunas = min(6, max(1, Int((largura - 112 + 40) / (380 + 40))))
    let aviso = "\(Int(altura.rounded()))/\(colunas)"
    if !forcar && aviso == ultimoAviso { return }
    if so == nil { ultimoAviso = aviso }
    let js = """
      (function(){var s=document.getElementById('tela-topo');if(!s){s=document.createElement('style');s.id='tela-topo';(document.head||document.documentElement).appendChild(s);}
      s.textContent=':root{--tela-topo:\(Int(altura.rounded()))px !important;--tela-colunas:\(colunas) !important}';})()
      """
    if let v = so { v.evaluateJavaScript(js) } else { for v in todasPaginas { v.evaluateJavaScript(js) } }
  }
  func windowDidResize(_ n: Notification) { avisarAlturaDaBarra(); posicionarAlca(); posicionarMini() }
  func windowDidEnterFullScreen(_ n: Notification) { avisarAlturaDaBarra(); posicionarAlca() }
  func windowDidExitFullScreen(_ n: Notification) { avisarAlturaDaBarra(); posicionarAlca() }

  // ---------- navigation ----------
  func webView(_ w: WKWebView, didCommit n: WKNavigation!) {
    redeVoltou(w)
    // the page that was floating is gone and could not say goodbye: the corner video comes back into view
    if w === player, emPiP { emPiP = false; saindoPiPPorNos = false; moldura.alphaValue = 1; atualizarBotaoPiP() }
    avisarAlturaDaBarra(forcar: true, em: w)
  }
  func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
    prontaEm[ObjectIdentifier(w)] = Date()
    if w === web { DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.verVersao() } }
    if w !== web { marcarDescanso() }
    avisarAlturaDaBarra(forcar: true, em: w)
    if w === web {
      marcarSecao()
      for t in [1.5, 5.0] { DispatchQueue.main.asyncAfter(deadline: .now() + t) { [weak self] in self?.atualizarFotoConta() } }
    }
    if w === player {
      w.evaluateJavaScript("window.telaFila && window.telaFila(\(fila.count))")
      if moldura.superview != nil { w.evaluateJavaScript("window.telaMini && window.telaMini(true)") }
    }
    //Subscriptions finished: starts loading the other tabs in the background
    if !comecouPre && w === paginas[ABA_INICIAL] { comecouPre = true; comecarPreCarregamento(); DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.adiantarPlayer() } }
    else if w === carregandoPre { proximaPre() }
  }

  func webView(_ w: WKWebView, decidePolicyFor acao: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
    guard let u = acao.request.url, acao.targetFrame?.isMainFrame ?? true else { decisionHandler(.allow); return }
    if u.scheme == "about" || u.scheme == "blob" || u.scheme == "data" { decisionHandler(.allow); return }
    if u.scheme == "mailto" { if acao.navigationType == .linkActivated { abrirForaDoApp(u) }; decisionHandler(.cancel); return }
    //external link that goes through YouTube's /redirect: opens the destination directly in the browser
    if hostDeDentro(u.host), u.path == "/redirect",
       let q = URLComponents(url: u, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "q" })?.value,
       let fora = URL(string: q) {
      abrirDestino(fora); decisionHandler(.cancel); return
    }
    //Shorts opens as a normal video
    if hostDeDentro(u.host), u.path.hasPrefix("/shorts/") {
      let id = u.path.dropFirst("/shorts/".count).split(separator: "/").first.map(String.init) ?? ""
      let valido = !id.isEmpty && id.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }
      decisionHandler(.cancel)
      w.load(URLRequest(url: URL(string: SITE + (valido ? "/watch?v=" + id : ABA_INICIAL))!))
      return
    }
    if !hostDeDentro(u.host), u.scheme == "http" || u.scheme == "https" {
      abrirDestino(u); decisionHandler(.cancel); return
    }
    // Google link in the video page (the "Learn more" notes, for example): would open over the video
    if w === player, acao.navigationType == .linkActivated, soDoGoogle(u) {
      abrirForaDoApp(u); decisionHandler(.cancel); return
    }
    // Music or Studio link in a description: opens in its place, not over the video
    if w === player, acao.navigationType == .linkActivated, let h = u.host?.lowercased(), h.hasSuffix(".youtube.com"), h != "www.youtube.com" {
      decisionHandler(.cancel)
      if h == "music.youtube.com" { abrirLinks([u]) } else { if web === player { encolherPlayer() }; abrir(u.absoluteString) }
      return
    }
    //video opened in a tab goes to the player; in the player, a non-video page goes to a tab
    if w !== player, let c = caminhoDeVideo(u) {
      decisionHandler(.cancel); abrirVideo(c); return
    }
    if let p = player, w === p, let h = u.host?.lowercased(), h == "www.youtube.com" || h == "youtube.com",
       u.path != "/watch", !u.path.hasPrefix("/signin"), !u.path.hasPrefix("/embed") {
      //the player hasn't even opened the first page yet: it wasn't a click, it was YouTube redirecting. Try the video again.
      if w.backForwardList.currentItem == nil {
        NSLog("unfeed: o YouTube desviou o vídeo pra %@", u.path)
        decisionHandler(.cancel); DispatchQueue.main.async { self.insistirNoVideo(w) }; return
      }
      decisionHandler(.cancel)
      abrirNaAba(u.path + (u.query.map { "?" + $0 } ?? ""))
      return
    }
    decisionHandler(.allow)
  }

  // a youtu.be or YouTube address behind an outside link is still ours; the rest goes to the browser
  func abrirDestino(_ u: URL) {
    switch Links.destino(u) {
    case .video, .pagina, .musica: abrirLinks([u])
    case .fora, .nada: abrirForaDoApp(u)
    }
  }
  // Google, minus the sign-in screen, which has to stay in the app
  func soDoGoogle(_ u: URL) -> Bool {
    guard let h = u.host?.lowercased(), h != "accounts.google.com" else { return false }
    return ["google.com", "google.com.br"].contains { h == $0 || h.hasSuffix("." + $0) }
  }

  //new windows (target=_blank): YouTube and Google stay here, the rest go to the browser
  func webView(_ w: WKWebView, createWebViewWith c: WKWebViewConfiguration, for acao: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
    if let u = acao.request.url {
      if let c = caminhoDeVideo(u) { abrirVideo(c) }
      else if w === player, soDoGoogle(u) { abrirForaDoApp(u) }
      else if hostDeDentro(u.host) { w.load(URLRequest(url: u)) } else { abrirDestino(u) }
    }
    return nil
  }

  // back to the same second, not to the start
  func recuperarPlayer(_ w: WKWebView) {
    let salvo = UserDefaults.standard.dictionary(forKey: "tocando")
    guard let u = [w.url, videoPedido].compactMap({ $0 }).first(where: { idDoVideo($0) != nil }), let id = idDoVideo(u),
          var c = URLComponents(url: u, resolvingAgainstBaseURL: false) else { w.reload(); return }
    c.queryItems = (c.queryItems ?? []).filter { $0.name != "t" }
    if salvo?["id"] as? String == id, let t = salvo?["t"] as? Double, t > 3 { c.queryItems?.append(URLQueryItem(name: "t", value: "\(Int(t))s")) }
    w.load(URLRequest(url: c.url ?? u))
  }
  //macOS terminates background page processes when memory is low (with preloading, each tab weighs
  //hundreds of MB). Reloading all at once brought the out-of-memory issue back: only the visible one reloads immediately.
  func webViewWebContentProcessDidTerminate(_ w: WKWebView) {
    let k = ObjectIdentifier(w)
    if w === reserva { largarReserva(); return }
    guard w === web || w === player else { caidas.insert(k); return }
    // three falls in a minute: insisting would only heat the Mac. It loads again on the next click
    quedas[k] = (quedas[k] ?? []).filter { Date().timeIntervalSince($0) < 60 } + [Date()]
    guard quedas[k]!.count < 4 else { caidas.insert(k); return }
    if w === player {
      if cinema { sairCinema() }
      recuperarPlayer(w); return
    }
    if w.url == nil { w.load(URLRequest(url: enderecoDaAba(abaAtual))) } else { w.reload() }
  }

  // ---------- test mode: only enables with YT_DEPURAR=<folder> in the environment ----------
  //<folder>/comando.js runs on the page and the response goes to resultado.txt;
  //<folder>/foto (empty file) becomes page foto.png; <folder>/ir.txt opens the address inside.
  var relogio: Timer?
  func ligarDepuracao() {
    guard let p = chaveDeTeste("YT_DEPURAR") else { return }
    let pasta = URL(fileURLWithPath: p)
    let fm = FileManager.default
    relogio = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
      guard let self = self else { return }
      let ir = pasta.appendingPathComponent("ir.txt")
      if let s = try? String(contentsOf: ir, encoding: .utf8) {
        try? fm.removeItem(at: ir); self.abrir(s.trimmingCharacters(in: .whitespacesAndNewlines))
      }
      //aba.txt: switches tab like a click on the bar; estado: lists open pages in estado.txt
      let aba = pasta.appendingPathComponent("aba.txt")
      if let c = try? String(contentsOf: aba, encoding: .utf8) {
        try? fm.removeItem(at: aba); self.navegarAba(c.trimmingCharacters(in: .whitespacesAndNewlines))
      }
      let est = pasta.appendingPathComponent("estado")
      if fm.fileExists(atPath: est.path) {
        try? fm.removeItem(at: est)
        let linhas = self.paginas.map { c, v in "\(c) | carregando=\(v.isLoading) | url=\(v.url?.absoluteString ?? "-") | vista=\(v === self.web) | tema=\(v.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? "escuro" : "claro")" }
        let frente = self.fundo.subviews.last(where: { $0 is WKWebView }) as? WKWebView
        let nomeFrente = self.paginas.first(where: { $0.value === frente })?.key ?? "?"
        let texto = "abaAtual=\(self.abaAtual) frente=\(nomeFrente) modo=\(self.modoPre) fila=\(self.filaPre) player=\(self.player?.url?.absoluteString ?? "-") grande=\(self.playerCheio) mini=\(self.moldura.superview != nil) web=\(self.web === self.player ? "player" : "aba") filaLavs=\(self.fila.map { $0.id + ":" + $0.titulo }) pip=\(self.emPiP) canto=\(self.moldura.alphaValue) botaoPiP=\(self.botaoPiP?.isEnabled ?? false) tocando=\(self.tituloTocando) anim=\(self.web.layer?.animationKeys() ?? []) animMini=\(self.moldura.layer?.animationKeys() ?? []) opac=\(self.web.layer?.presentation()?.opacity ?? -1)\n" + linhas.sorted().joined(separator: "\n")
        try? texto.write(to: pasta.appendingPathComponent("estado.txt"), atomically: true, encoding: .utf8)
      }
      let cmdP = pasta.appendingPathComponent("comando-player.js")
      if let js = try? String(contentsOf: cmdP, encoding: .utf8) {
        try? fm.removeItem(at: cmdP)
        if let p = self.player {
          p.evaluateJavaScript(js) { r, e in
            let texto = e.map { "ERRO: \($0)" } ?? "\(r ?? "nil")"
            try? texto.write(to: pasta.appendingPathComponent("resultado-player.txt"), atomically: true, encoding: .utf8)
          }
        } else { try? "SEM PLAYER".write(to: pasta.appendingPathComponent("resultado-player.txt"), atomically: true, encoding: .utf8) }
      }
      let vid = pasta.appendingPathComponent("video.txt")
      if let c = try? String(contentsOf: vid, encoding: .utf8) {
        try? fm.removeItem(at: vid); self.abrirVideo(c.trimmingCharacters(in: .whitespacesAndNewlines))
      }
      let acao = pasta.appendingPathComponent("acao.txt")
      if let a = try? String(contentsOf: acao, encoding: .utf8) {
        try? fm.removeItem(at: acao)
        defer { NSLog("unfeed: depois da acao, mini=\(self.moldura.layer?.animationKeys() ?? []) player=\(self.player?.layer?.animationKeys() ?? [])") }
        switch a.trimmingCharacters(in: .whitespacesAndNewlines) {
        case "grande": self.abrirPlayerGrande()
        case "mini": self.encolherPlayer()
        case "fechar": self.fecharPlayer()
        case "pip": self.alternarPiP()
        case "travar": self.abrirVideo("/watch?v=dQw4w9WgXcQ"); self.player?.stopLoading()   //mimics the video page that fails to load
        case "sairapp": self.entrarPiP()
        case "miniarrastar":   //presses, moves 90 points left and up, releases
          guard let w = self.window, self.moldura.superview != nil else { break }
          let f = self.moldura.frame, p0 = self.fundo.convert(NSPoint(x: f.minX + 60, y: f.minY + 60), to: nil)
          for (t, d) in [(NSEvent.EventType.leftMouseDown, 0.0), (.leftMouseDragged, 45), (.leftMouseDragged, 90), (.leftMouseUp, 90)] {
            if let e = NSEvent.mouseEvent(with: t, location: NSPoint(x: p0.x - d, y: p0.y + d), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1) { NSApp.postEvent(e, atStart: false) }
          }
        //real clicks on the corner video, via the app event queue, at a human hand's rhythm (0.16 s between them)
        case "minium", "miniduplo", "minidireito", "miniduplodireito":
          guard let w = self.window, self.moldura.superview != nil else { break }
          let nome = a.trimmingCharacters(in: .whitespacesAndNewlines), dir = nome.hasSuffix("direito"), f = self.moldura.frame
          let ponto = self.fundo.convert(NSPoint(x: f.minX + 60, y: f.minY + 60), to: nil)
          self.menuDeTeste = nil
          for k in 1...(nome.contains("duplo") ? 2 : 1) { DispatchQueue.main.asyncAfter(deadline: .now() + Double(k - 1) * 0.16) {
            for t in dir ? [NSEvent.EventType.rightMouseDown, .rightMouseUp] : [.leftMouseDown, .leftMouseUp] {
              if let e = NSEvent.mouseEvent(with: t, location: ponto, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: k, pressure: 1) { NSApp.postEvent(e, atStart: false) }
            }
          } }
        case "cliquemini", "cliqueaumentar", "cliquefechar", "cliquetocar":
          guard let w = self.window, self.moldura.superview != nil else { break }
          let f = self.moldura.frame
          let alvo: NSPoint
          switch a.trimmingCharacters(in: .whitespacesAndNewlines) {
          case "cliqueaumentar": alvo = NSPoint(x: f.maxX - 23, y: f.maxY - 23)
          case "cliquetocar": alvo = NSPoint(x: f.midX, y: f.midY)
          case "cliquefechar": alvo = NSPoint(x: f.minX + 23, y: f.maxY - 23)
          default: alvo = NSPoint(x: f.minX + 60, y: f.minY + 60)
          }
          let ponto = self.fundo.convert(alvo, to: nil)
          let ev = { (t: NSEvent.EventType) in NSEvent.mouseEvent(with: t, location: ponto, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                                   windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1) }
          //the "release" goes to the event queue before the "press": the button waits for it
          if let solta = ev(.leftMouseUp), let aperta = ev(.leftMouseDown) {
            NSApp.postEvent(solta, atStart: false)
            w.sendEvent(aperta)
          }
        default: break
        }
      }
      //mouse.txt: "move x y" or "click x y" on the visible page (page coordinates from the top): real event, only within this window
      let mouse = pasta.appendingPathComponent("mouse.txt")
      if let c = try? String(contentsOf: mouse, encoding: .utf8), let w = self.window {
        try? fm.removeItem(at: mouse)
        let q = c.split(separator: " ").map(String.init)
        if q.count >= 3, let x = Double(q[1]), let y = Double(q[2]) {
          let v: WKWebView = self.web
          let ponto = v.convert(NSPoint(x: x, y: v.isFlipped ? y : v.bounds.height - y), to: nil)
          let ev = { (t: NSEvent.EventType) in NSEvent.mouseEvent(with: t, location: ponto, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                                   windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1) }
          //background window doesn't receive "move": presses on an empty spot at the top and releases at the destination, which updates the hover
          if q[0] == "mover" {
            let canto = v.convert(NSPoint(x: v.bounds.midX, y: v.isFlipped ? 30 : v.bounds.height - 30), to: nil)
            let e2 = { (t: NSEvent.EventType, p: NSPoint) in NSEvent.mouseEvent(with: t, location: p, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                                                                windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1) }
            if let a = e2(.leftMouseDown, canto), let b = e2(.leftMouseDragged, ponto), let c = e2(.leftMouseUp, ponto) { v.mouseDown(with: a); v.mouseDragged(with: b); v.mouseUp(with: c) }
          }
          if q[0] == "duplo" {   //real double click: left ("double x y")
            for k in 1...2 { for t in [NSEvent.EventType.leftMouseDown, .leftMouseUp] { if let e = NSEvent.mouseEvent(with: t, location: ponto, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: k, pressure: 1) { t == .leftMouseDown ? v.mouseDown(with: e) : v.mouseUp(with: e) } } }
          }
          if q[0] == "direito", let d = ev(.rightMouseDown), let u = ev(.rightMouseUp) { self.menuDeTeste = nil; v.rightMouseDown(with: d); v.rightMouseUp(with: u) }
          if q[0] == "clicar", let d = ev(.leftMouseDown), let u = ev(.leftMouseUp) { v.mouseDown(with: d); v.mouseUp(with: u) }
        }
      }
      let pedidoMenuD = pasta.appendingPathComponent("menu.txt")
      if let c = try? String(contentsOf: pedidoMenuD, encoding: .utf8) { try? fm.removeItem(at: pedidoMenuD); self.comandoDeMenu(c, pasta) }
      let cmd = pasta.appendingPathComponent("comando.js")
      if let js = try? String(contentsOf: cmd, encoding: .utf8) {
        try? fm.removeItem(at: cmd)
        self.web.evaluateJavaScript(js) { r, e in
          let texto = e.map { "ERRO: \($0)" } ?? "\(r ?? "nil")"
          try? texto.write(to: pasta.appendingPathComponent("resultado.txt"), atomically: true, encoding: .utf8)
        }
      }
      //fotoajustes: draws the Settings window off-screen (doesn't open anything on screen)
      let pedidoAj = pasta.appendingPathComponent("fotoajustes")
      if let tema = try? String(contentsOf: pedidoAj, encoding: .utf8), let j = (tema.contains("guia") ? Guia() : Ajustes(dono: self)).window, let v = (j.contentView as? NSScrollView)?.documentView ?? j.contentView {
        NSLog("unfeed: janela \(j.frame.size) lista \(v.fittingSize)")
        try? fm.removeItem(at: pedidoAj)
        j.appearance = NSAppearance(named: tema.contains("escuro") ? .darkAqua : .aqua)
        v.layoutSubtreeIfNeeded()
        if let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) {
          j.effectiveAppearance.performAsCurrentDrawingAppearance {
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
            NSColor.windowBackgroundColor.setFill(); v.bounds.fill()
            NSGraphicsContext.restoreGraphicsState()
            v.cacheDisplay(in: v.bounds, to: rep)
          }
          try? rep.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("fotoajustes.png"))
        }
      }
      //fotolista: draws the queue list off-screen
      let pedidoLista = pasta.appendingPathComponent("fotolista")
      if fm.fileExists(atPath: pedidoLista.path) {
        try? fm.removeItem(at: pedidoLista)
        let l = ListaFila(); l.dono = self
        let j = NSPanel(contentRect: l.view.bounds, styleMask: [.borderless], backing: .buffered, defer: true)
        j.appearance = NSAppearance(named: .darkAqua); j.contentView = l.view; l.recarregar()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
          guard let rep = l.view.bitmapImageRepForCachingDisplay(in: l.view.bounds) else { return }
          j.effectiveAppearance.performAsCurrentDrawingAppearance {
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
            NSColor.windowBackgroundColor.setFill(); l.view.bounds.fill()
            NSGraphicsContext.restoreGraphicsState()
            l.view.cacheDisplay(in: l.view.bounds, to: rep)
          }
          try? rep.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("fotolista.png"))
        }
      }
      //lista.txt: the queue list in a window that never appears, with a real mouse: "open", "click x y", "drag x y x2 y2", "foto name" (y from top)
      let pedidoL = pasta.appendingPathComponent("lista.txt")
      if let c = try? String(contentsOf: pedidoL, encoding: .utf8) {
        try? fm.removeItem(at: pedidoL)
        let q = c.split(separator: " ").map(String.init), n = q.dropFirst().compactMap(Double.init)
        if q[0] == "abrir" {
          let l = ListaFila(); l.dono = self
          let j = NSPanel(contentRect: l.view.bounds, styleMask: [.borderless], backing: .buffered, defer: false)
          j.appearance = NSAppearance(named: .darkAqua); j.contentView = l.view
          let pop = NSPopover(); pop.contentViewController = l; self.popoverFila = pop
          j.alphaValue = 0; j.ignoresMouseEvents = true; j.setFrameOrigin(NSPoint(x: -9000, y: -9000)); j.orderBack(nil)   //transparent and off-screen: this is the only way the window accepts mouse input
          self.janelaLista = j; l.recarregar()
        }
        if let j = self.janelaLista, let v = j.contentView {
          let ev = { (t: NSEvent.EventType, x: Double, y: Double) in NSEvent.mouseEvent(with: t, location: NSPoint(x: x, y: Double(v.bounds.height) - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: j.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)! }
          if q[0] == "clicar" { NSApp.postEvent(ev(.leftMouseUp, n[0], n[1]), atStart: false); j.sendEvent(ev(.leftMouseDown, n[0], n[1])) }
          if q[0] == "arrastar" {
            j.sendEvent(ev(.leftMouseDown, n[0], n[1]))
            for k in 1...12 { let f = Double(k) / 12; j.sendEvent(ev(.leftMouseDragged, n[0] + (n[2] - n[0]) * f, n[1] + (n[3] - n[1]) * f)) }
            j.sendEvent(ev(.leftMouseUp, n[2], n[3]))
          }
          if q[0] == "arrastarlento" {   //at a human hand's rhythm, with the list being updated in between
            j.sendEvent(ev(.leftMouseDown, n[0], n[1]))
            for k in 1...30 { DispatchQueue.main.asyncAfter(deadline: .now() + Double(k) * 0.03) {
              let f = Double(k) / 30; j.sendEvent(ev(.leftMouseDragged, n[0] + (n[2] - n[0]) * f, n[1] + (n[3] - n[1]) * f))
              if k == 10 || k == 20 { self.filaMudou() }
              if k == 30 { j.sendEvent(ev(.leftMouseUp, n[2], n[3])) }
            } }
          }
          if q[0] == "foto", let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) {
            j.effectiveAppearance.performAsCurrentDrawingAppearance {
              NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
              NSColor.windowBackgroundColor.setFill(); v.bounds.fill(); NSGraphicsContext.restoreGraphicsState()
              v.cacheDisplay(in: v.bounds, to: rep)
            }
            try? rep.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("lista.png"))
          }
        }
      }
      //ajuste.txt: "N" clicks toggle N in Settings; "lista N valor" selects item N in list
      let pedidoClique = pasta.appendingPathComponent("ajuste.txt")
      if let c = try? String(contentsOf: pedidoClique, encoding: .utf8), let v = Ajustes(dono: self).window?.contentView {
        try? fm.removeItem(at: pedidoClique)
        func todos(_ x: NSView) -> [NSView] { [x] + x.subviews.flatMap(todos) }
        let q = c.split(separator: " ").map(String.init)
        if q.count == 1, let n = Int(q[0]) { (todos(v).compactMap { $0 as? ChaveComAcao })[n].performClick(nil) }
        if q.count == 3, let n = Int(q[1]) {
          let p = (todos(v).compactMap { $0 as? PopUpComAcao })[n]
          if let i = p.itemArray.firstIndex(where: { ($0.representedObject as? String) == q[2] }) { p.selectItem(at: i); p.mudou() }
        }
      }
      //fila.txt: "tirar N", "tocar N", "mover A B", "limpar": the queue list actions
      let pedidoFila = pasta.appendingPathComponent("fila.txt")
      if let c = try? String(contentsOf: pedidoFila, encoding: .utf8) {
        try? fm.removeItem(at: pedidoFila)
        let q = c.split(separator: " ").map(String.init), n = q.dropFirst().compactMap(Int.init)
        switch q.first ?? "" {
        case "tirar": self.tirarDaFila(n[0])
        case "tocar": self.tocarDaFila(n[0])
        case "mover": self.moverNaFila(n[0], para: n[1])
        case "limpar": self.limparFila()
        default: break
        }
      }
      //fotomenu: draws the account menu items (icon and name) off-screen
      let pedidoMenu = pasta.appendingPathComponent("fotomenu")
      if fm.fileExists(atPath: pedidoMenu.path) {
        try? fm.removeItem(at: pedidoMenu)
        self.montarMenuConta()
        let itens = self.menuConta.items.flatMap { [$0] + ($0.submenu?.items ?? []) }.filter { $0.image != nil } + SECOES.map { s in let i = NSMenuItem(title: s.nome + " (aba atual)", action: nil, keyEquivalent: ""); i.image = icone(s.simbolo, cheio: true); return i } + ["fila", "pip", "conta"].map { s in let i = NSMenuItem(title: "barra: " + s, action: nil, keyEquivalent: ""); i.image = icone(s); return i }
        let img = NSImage(size: NSSize(width: 300, height: itens.count * 28), flipped: true) { r in
          NSColor(white: 0.16, alpha: 1).setFill(); r.fill()
          for (n, it) in itens.enumerated() {
            let q = NSRect(x: 12, y: n * 28 + 5, width: 18, height: 18)
            let t = NSImage(size: q.size, flipped: false) { z in it.image!.draw(in: z); NSColor.white.set(); z.fill(using: .sourceAtop); return true }
            t.draw(in: q)
            (it.title as NSString).draw(at: NSPoint(x: 40, y: q.minY + 1), withAttributes: [.foregroundColor: NSColor.white, .font: NSFont.menuFont(ofSize: 13)])
          }
          return true
        }
        if let d = img.tiffRepresentation, let b = NSBitmapImageRep(data: d) { try? b.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("fotomenu.png")) }
      }
      let pedidoBarra = pasta.appendingPathComponent("fotobarra")
      if fm.fileExists(atPath: pedidoBarra.path), let quadro = self.window?.contentView?.superview {
        try? fm.removeItem(at: pedidoBarra)
        if let rep = quadro.bitmapImageRepForCachingDisplay(in: quadro.bounds) {
          quadro.cacheDisplay(in: quadro.bounds, to: rep)
          try? rep.representation(using: .png, properties: [:])?.write(to: pasta.appendingPathComponent("fotobarra.png"))
        }
      }
      let pedido = pasta.appendingPathComponent("foto")
      if fm.fileExists(atPath: pedido.path) {
        try? fm.removeItem(at: pedido)
        self.web.takeSnapshot(with: nil) { img, _ in
          guard let img = img, let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
                let png = rep.representation(using: .png, properties: [:]) else { return }
          try? png.write(to: pasta.appendingPathComponent("foto.png"))
        }
      }
    }
  }
}

final class Delegado: NSObject, NSApplicationDelegate {
  var janela: Janela!
  private var esperando: [URL] = []

  // link clicked in another app; with Unfeed closed, it arrives before the window exists
  func application(_ a: NSApplication, open urls: [URL]) {
    if janela == nil { esperando += urls } else { janela.abrirLinks(urls) }
  }
  // test copies only: simulates a link received while the app is closed
  func applicationWillFinishLaunching(_ n: Notification) {
    if Janela.testando, let l = chaveDeTeste("YT_LINK").flatMap(URL.init(string:)) { application(NSApp, open: [l]) }
  }
  func applicationDidFinishLaunching(_ n: Notification) {
    // opened just to pass a link along: hands it to the browser and exits without showing a window
    let fora = esperando.compactMap { u -> URL? in if case .fora(let x) = Links.destino(u) { return x }; return nil }
    if !esperando.isEmpty, fora.count == esperando.count { Links.abrirNoNavegador(fora) { NSApp.terminate(nil) }; return }
    Janela.semRetomar = esperando.contains { if case .video = Links.destino($0) { return true }; return false }
    defer { if !esperando.isEmpty { janela.abrirLinks(esperando); esperando = [] } }
    janela = Janela()
    Bloqueio.aoFicarPronto = { [weak self] in self?.janela.recarregarSemBloqueio() }
    montarMenu()
    janela.showWindow(nil)
    // test mode: almost invisible window, without taking focus or mouse control
    if chaveDeTeste("YT_DEPURAR") != nil, chaveDeTeste("YT_VISIVEL") == nil {
      janela.window?.alphaValue = 0.02
      janela.window?.ignoresMouseEvents = true
      janela.window?.orderBack(nil)
      if chaveDeTeste("YT_PRIMEIRA") != nil, janela.primeiraVez { janela.abrirBoasVindas() }
      return
    }
    if janela.primeiraVez, !Janela.semRetomar { janela.abrirBoasVindas() }
    NSApp.activate(ignoringOtherApps: true)
  }
  func applicationWillTerminate(_ n: Notification) { Baixas.unica.parar() }
  func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { false }
  // out of the app with video playing: it floats once the window is all covered; returned: it goes back to its place
  func applicationDidResignActive(_ n: Notification) { janela?.vigiarCobertura() }
  func applicationDidBecomeActive(_ n: Notification) { janela?.pararDeVigiar(); janela?.sairPiPAoVoltar(); janela?.verVersao() }
  func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows: Bool) -> Bool {
    guard janela != nil else { return true }
    if !hasVisibleWindows { janela.showWindow(nil) }
    return true
  }

  func montarMenu() {
    let barra = NSMenu()
    func menu(_ titulo: String, _ itens: [NSMenuItem]) {
      let raiz = NSMenuItem(); let m = NSMenu(title: tr(titulo))
      itens.forEach { m.addItem($0) }
      raiz.submenu = m; barra.addItem(raiz)
    }
    func item(_ t: String, _ a: Selector?, _ k: String = "", _ mods: NSEvent.ModifierFlags = .command, alvo: AnyObject? = nil, tag: Int = 0) -> NSMenuItem {
      let i = NSMenuItem(title: tr(t.trimmingCharacters(in: .whitespaces)), action: a, keyEquivalent: k)
      i.keyEquivalentModifierMask = mods; i.target = alvo; i.tag = tag
      return i
    }
    menu("Unfeed", [
      item("Sobre o Unfeed", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), ""),
      .separator(),
      item("Ajustes…", #selector(Janela.abrirAjustes), ","),
      .separator(),
      item("Ocultar Unfeed", #selector(NSApplication.hide(_:)), "h"),
      item("Ocultar Outros", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]),
      .separator(),
      item("Encerrar Unfeed", #selector(NSApplication.terminate(_:)), "q"),
    ])
    menu("Editar", [
      item("Desfazer", Selector(("undo:")), "z"),
      item("Refazer", Selector(("redo:")), "z", [.command, .shift]),
      .separator(),
      item("Recortar", #selector(NSText.cut(_:)), "x"),
      item("Copiar", #selector(NSText.copy(_:)), "c"),
      item("Colar", #selector(NSText.paste(_:)), "v"),
      item("Selecionar Tudo", #selector(NSText.selectAll(_:)), "a"),
      .separator(),
      Teclado.item(Teclado.navegar[0]),
    ] + Teclado.apelido("buscar", "cmd+l"))
    let tecla = { (id: String) in Teclado.item(Teclado.todas.first { $0.id == id }!) }
    var ver: [NSMenuItem] = Teclado.abas.map(Teclado.item)
    let abas = NSMenuItem(title: tr("Abas na Barra"), action: nil, keyEquivalent: "")
    abas.submenu = janela.menuDeAbas()
    ver += [abas]
    // cinema mode removed: double clicking the video toggles the floating video
    ver += [.separator(), tecla("aumentar")] + Teclado.apelido("aumentar", "cmd+=") + [tecla("diminuir"), tecla("tamanho"),
            .separator(), tecla("recarregar"), .separator(), tecla("cheia")]
    menu("Visualizar", ver)
    menu("Vídeo", Teclado.video.map(Teclado.item))
    menu("Navegar", [tecla("voltar"), tecla("avancar")])
    let janelaMenu = NSMenu(title: tr("Janela"))
    janelaMenu.addItem(item("Fechar", #selector(NSWindow.performClose(_:)), "w"))
    janelaMenu.addItem(item("Minimizar", #selector(NSWindow.performMiniaturize(_:)), "m"))
    janelaMenu.addItem(item("Zoom", #selector(NSWindow.performZoom(_:))))
    let raizJanela = NSMenuItem(); raizJanela.submenu = janelaMenu; barra.addItem(raizJanela)
    NSApp.windowsMenu = janelaMenu
    NSApp.mainMenu = barra
  }
}

let app = NSApplication.shared
let delegado = Delegado()
app.delegate = delegado
app.setActivationPolicy(.regular)
app.run()
