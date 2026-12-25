// Unfeed Guide: what each click does, shortcuts, and automated app features. Opened via Settings.
import AppKit

final class Guia: NSWindowController {
  static let largura: CGFloat = 560, altura: CGFloat = 640, margem: CGFloat = 24, recuo: CGFloat = 14, coluna: CGFloat = 176
  // (action, result): one line per item, in order of use
  static var partes: [(String, [(String, String)])] { [
    ("No vídeo", [
      ("1 clique", "Toca ou pausa."),
      ("2 cliques", "Tela cheia. Mais 2, ou Esc, pra sair."),
      ("2 cliques com o direito", "Vídeo flutuante, por cima dos outros apps."),
      ("1 clique com o direito", "Menu: miniplayer, vídeo flutuante, repetir, legenda, lembrar neste canal, foto do momento e copiar link."),
      ("− e + ao lado do tempo", "Velocidade de 0,25 em 0,25. Clique no número pra voltar a 1x."),
    ]),
    ("Miniplayer", [
      ("Trocar de aba", "O vídeo vai pro canto e continua tocando."),
      ("1 clique nele", "Volta pro tamanho grande."),
      ("2 cliques nele", "Tela cheia."),
      ("2 com o direito nele", "Vídeo flutuante, por cima dos outros apps."),
      ("X", "Fecha o vídeo de vez."),
    ]),
    ("Fila", [
      ("Passar o mouse na capa", "Aparecem dois botões: Assistir mais tarde e Adicionar à fila."),
      ("Botão da fila, no topo", "Abre a lista. Arraste pra mudar a ordem, X pra tirar, clique na capa pra tocar."),
      ("Fechar o app", "A fila fica guardada."),
    ]),
    ("Baixar", [
      ("Num vídeo", "3 pontinhos ou botão direito: Baixar vídeo, a transcrição ou a capa."),
      ("Transcrição", "Em texto, texto com o tempo ou legenda SRT, na língua que você escolher."),
      ("Só o som", "Na janela que abre, junto com a qualidade e a pasta."),
      ("Botão de baixar, no topo", "Aparece quando há downloads. Mostra o andamento e acha o arquivo no Finder."),
      ("O que precisa", "O yt-dlp e o ffmpeg, gratuitos. Se faltarem, o Unfeed oferece instalar."),
    ]),
    ("Selecionar vários", [
      ("Passar o mouse na capa", "Aparece um círculo no canto. Clique nele e depois nos outros vídeos."),
      ("Com ⇧", "Marca todos entre um e outro."),
      ("Barra de baixo", "Põe os marcados na fila, baixa todos ou marca a página inteira. Esc sai."),
    ]),
    ("Botão direito", [
      ("Num vídeo", "Tocar em seguida, no canto ou pôr na fila, salvar e copiar o link."),
      ("Num canal", "Os vídeos mais novos, pôr num grupo, fixar nos atalhos ou esconder o canal."),
      ("Numa playlist", "Tocar ou pôr tudo na fila."),
      ("Nos ícones do topo", "Atalhos de cada aba: filtros no Início, canais fixados, últimas playlists e últimos vídeos."),
    ]),
    ("Do seu jeito", [
      ("Grupos de canais", "Na página Canais, o botão + põe o canal num grupo. Os grupos viram filtros ali e em cima das Inscrições."),
      ("Lembrar neste canal", "Botão direito no vídeo: guarda a velocidade, a legenda ou a qualidade só pra aquele canal."),
      ("Esconder por palavra", "Nos Ajustes. Vale a palavra inteira: gol não esconde golfe."),
      ("Título original", "O YouTube traduz título sozinho. Aqui aparece o que o canal escreveu."),
      ("Sem isca", "Tira maiúsculas e emoji do título. Com o mouse parado nele, aparece o original."),
      ("Já vistos e só de membros", "Somem do Início, das Inscrições e das sugestões. O Histórico e as playlists continuam inteiros."),
      ("Bloquear anúncios", "Vem ligado, com o uBlock Origin Lite. Pra desligar, use a chave nos Ajustes. Precisa do macOS 15.4."),
      ("Pular patrocínio", "Pula os trechos marcados pela comunidade do SponsorBlock. Clique em Voltar no aviso pra assistir."),
    ]),
    ("Teclado", Teclado.guia),
    ("O que o Unfeed faz sozinho", [
      ("Outra língua", "Põe a dublagem escolhida nos Ajustes. Sem dublagem, liga a legenda."),
      ("Qualidade", "A que você escolheu nos Ajustes."),
      ("Cobrir a janela", "Quando outra janela cobre o Unfeed inteiro, o vídeo vira flutuante. Dá pra desligar nos Ajustes."),
      ("Links de outros apps", "Com a chave ligada nos Ajustes, link do YouTube clicado em outro app abre aqui."),
      ("Limpeza", "Sem Shorts, Joguinhos, postagens e Hype."),
    ]),
    ("Bom saber", [
      ("Salvar e inscrever", "Assistir mais tarde, playlists e inscrição precisam da sua conta conectada."),
      ("Canais escondidos", "Só neste Mac. Voltam pelo botão direito no ícone do Início."),
      ("Atalhos do botão direito", "Playlists, canais e vídeos recentes ficam guardados só neste Mac."),
      ("4K", "Gasta mais internet e bateria. Se travar, volte pra 1080p."),
    ]),
  ] }
  convenience init() {
    let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: Guia.largura, height: Guia.altura), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: true)
    w.title = tr("Guia do Unfeed")
    w.isReleasedWhenClosed = false
    w.contentMinSize = NSSize(width: Guia.largura, height: 360)
    w.contentMaxSize = NSSize(width: Guia.largura, height: 2000)
    self.init(window: w)
    let rolagem = NSScrollView()
    rolagem.hasVerticalScroller = true
    rolagem.drawsBackground = false
    let pilha = Guia.montar(), fundo = FundoVirado()
    for v in [pilha, fundo] as [NSView] { v.translatesAutoresizingMaskIntoConstraints = false }
    fundo.addSubview(pilha)
    rolagem.documentView = fundo
    w.contentView = rolagem
    NSLayoutConstraint.activate([
      fundo.topAnchor.constraint(equalTo: rolagem.contentView.topAnchor), fundo.leadingAnchor.constraint(equalTo: rolagem.contentView.leadingAnchor),
      fundo.widthAnchor.constraint(equalToConstant: Guia.largura),
      pilha.topAnchor.constraint(equalTo: fundo.topAnchor), pilha.bottomAnchor.constraint(equalTo: fundo.bottomAnchor),
      pilha.leadingAnchor.constraint(equalTo: fundo.leadingAnchor), pilha.widthAnchor.constraint(equalToConstant: Guia.largura),
    ])
  }
  final class FundoVirado: NSView { override var isFlipped: Bool { true } }
  static func montar() -> NSStackView {
    let pilha = NSStackView()
    pilha.orientation = .vertical; pilha.alignment = .leading; pilha.spacing = 8
    pilha.edgeInsets = NSEdgeInsets(top: 20, left: margem, bottom: 24, right: margem)
    let dentro = largura - 2 * margem
    for (titulo, linhas) in partes {
      if let ultimo = pilha.arrangedSubviews.last { pilha.setCustomSpacing(20, after: ultimo) }
      let t = NSTextField(labelWithString: tr(titulo))
      t.font = .systemFont(ofSize: 13, weight: .semibold)
      pilha.addArrangedSubview(t)
      let cartao = NSBox()
      cartao.boxType = .custom; cartao.titlePosition = .noTitle; cartao.cornerRadius = 10; cartao.borderWidth = 0; cartao.contentViewMargins = .zero
      cartao.fillColor = NSColor(name: nil) { $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? NSColor(white: 1, alpha: 0.06) : NSColor(white: 0, alpha: 0.045) }
      let grade = NSGridView(views: linhas.map { a, b in
        let e = NSTextField(wrappingLabelWithString: tr(a)), d = NSTextField(wrappingLabelWithString: tr(b))
        e.font = .systemFont(ofSize: 13, weight: .medium); d.font = .systemFont(ofSize: 13); d.textColor = .secondaryLabelColor
        e.preferredMaxLayoutWidth = coluna; d.preferredMaxLayoutWidth = dentro - 2 * recuo - coluna - 16
        for x in [e, d] { x.isSelectable = false }
        return [e, d]
      })
      grade.rowSpacing = 12; grade.columnSpacing = 16
      grade.column(at: 0).width = coluna
      grade.column(at: 1).width = dentro - 2 * recuo - coluna - 16
      grade.rowAlignment = .firstBaseline
      grade.translatesAutoresizingMaskIntoConstraints = false
      cartao.contentView?.addSubview(grade)
      if let c = cartao.contentView {
        NSLayoutConstraint.activate([grade.topAnchor.constraint(equalTo: c.topAnchor, constant: 12), grade.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -12),
                                     grade.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: recuo), grade.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -recuo)])
      }
      pilha.addArrangedSubview(cartao)
      cartao.widthAnchor.constraint(equalToConstant: dentro).isActive = true
    }
    return pilha
  }
}
extension Janela {
  @objc func abrirGuia() {
    // rebuilt when closed: the shortcuts or the language may have changed since
    if guiaJanela?.window?.isVisible != true { guiaJanela = Guia() }
    if Janela.testando { return }
    if guiaJanela?.window?.isVisible != true { guiaJanela?.window?.center() }
    guiaJanela?.showWindow(nil)
    guiaJanela?.window?.makeKeyAndOrderFront(nil)
  }
}
