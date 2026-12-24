<p align="center"><img src="icon.png" width="128" alt="Ícone do Unfeed"></p>
<h1 align="center">Unfeed</h1>
<p align="center"><b>Um jeito calmo e nativo de ver YouTube no Mac.</b></p>
<p align="center"><a href="README.md">English</a> · Português</p>

![Um vídeo tocando no Unfeed](docs/player.png)

O Unfeed é um app pequeno de macOS, escrito em Swift. Ele abre o YouTube numa janela limpa, sem Shorts, Joguinhos nem Hype, e soma o que falta no site: fila que continua lá depois de fechar o app, grupos de canais e ajustes lembrados por canal. Ele usa o motor de páginas que já vem no macOS, sem carregar um navegador junto.

> App não oficial. Não é afiliado, apoiado nem patrocinado pelo YouTube ou pelo Google. YouTube é marca do Google LLC.

## O que ele faz

### Página mais quieta
- Sem Shorts, Joguinhos, postagens e Hype no Início, na busca e nos canais. Link de Short abre como vídeo normal.
- Esconde vídeo por palavra no título. Só palavra inteira: `car` não esconde `cartoon`.
- Esconde um canal com o botão direito.
- Comentários e recomendações podem ser desligados.

### Seus canais, do seu jeito
- **Grupos de canais.** Na página Canais, clique em Novo grupo, marque os canais e dê um nome. O grupo vira filtro ali e no topo das Inscrições. A mesma página tem busca, ordenação e botão de cancelar inscrição em cada cartão.
- **Lembrar neste canal.** Velocidade, legenda e qualidade guardadas só pra um canal.
- **Título original.** O YouTube traduz título de vídeo sozinho. O Unfeed mostra o que o canal escreveu.
- **Sem isca.** O título perde maiúsculas, emoji e "!!!". Se a comunidade do [DeArrow](https://dearrow.ajay.app/) escreveu um título melhor na mesma língua, entra o dela. Com o mouse parado no título, aparece o original.
- **Esconder o que sobra.** Vídeo já visto e vídeo só de membros somem do Início, das Inscrições e das sugestões. Cada um tem a própria chave nos Ajustes.
- **Pular patrocínio.** Vem desligado. Pula os trechos marcados pela comunidade do SponsorBlock, com um botão Voltar pra quem quiser ver.

### Player melhor
- **Fila** que se arruma arrastando. Continua lá depois de fechar o app.
- **Miniplayer** que segue tocando no canto enquanto você navega.
- **Vídeo flutuante** ao sair do app.
- Velocidade de 0,25 em 0,25 e 10 segundos pra trás e pra frente, do lado do tempo.
- Qualidade, dublagem e legenda padrão. Em vídeo de outra língua, o Unfeed liga a dublagem escolhida, ou a legenda se não houver dublagem.
- **Capítulos** abrem em lista, do lado do vídeo.
- Copia a foto do momento, ou o link daquele ponto.

### Em casa no Mac
- Menus do botão direito em vídeos, canais, playlists e abas.
- Link do YouTube clicado em outro app pode abrir aqui. Liga nos Ajustes: o macOS pede confirmação, e os outros links continuam indo pro navegador. Link clicado dentro do navegador fica nele.
- Atalhos de teclado que dá pra trocar.
- Exporta ajustes, grupos, fila e atalhos pra um arquivo, e importa em outro Mac.
- YouTube Music numa aba própria.
- Tema claro e escuro, e a barra de vidro do sistema no macOS 26.
- Português, inglês e espanhol.

## Instalar

Precisa de macOS 13 ou mais novo, em Apple Silicon ou Intel.

### Baixar

1. Pegue o `Unfeed-1.0.0.zip` na [última versão](https://github.com/lavinialencar/unfeed/releases/latest), abra o zip e mova o Unfeed pra pasta Aplicativos.
2. Abra o app. O macOS vai dizer que não consegue verificar, porque o Unfeed não tem a assinatura paga da Apple.
3. Vá em Ajustes do Sistema, depois Privacidade e Segurança, e clique em **Abrir Mesmo Assim**. É uma vez só.

### Montar no seu Mac

Instale as ferramentas da Apple com `xcode-select --install` e rode:

```bash
git clone https://github.com/lavinialencar/unfeed.git
cd unfeed
./build.sh
```

O app é montado, instalado em `/Applications` e aberto. Montado no seu Mac, ele abre sem o aviso acima.

## Cliques e atalhos

| No vídeo | |
|---|---|
| 1 clique | Toca ou pausa |
| 2 cliques | Tela cheia |
| 1 clique direito | Menu |
| 2 cliques direitos | Vídeo flutuante |

No miniplayer, 1 clique traz o vídeo de volta ao tamanho grande. Os outros três funcionam igual.

| Teclado | |
|---|---|
| ⌘1 a ⌘7 | Abre as abas |
| ⌘F | Busca |
| ⌘[ e ⌘] | Voltar e avançar |
| ⌘R | Recarregar |
| ⌘+ ⌘− ⌘0 | Tamanho da interface |
| ⇧⌘K | Toca ou pausa |
| ⇧⌘N, ⇧⌘L | Próximo da fila, abrir a fila |
| ⇧⌘M, ⇧⌘P | Miniplayer, vídeo flutuante |
| ⇧⌘W | Fecha o vídeo |

Pra trocar qualquer um, abra os Ajustes, depois Atalhos de teclado. `unfeed://watch?v=ID` abre um vídeo pelos Atalhos do Mac ou por um script.

## Privacidade

- Não existe servidor do Unfeed, nem contagem de uso.
- O login do Google é feito dentro do app e fica no seu Mac.
- Grupos, fila, canais escondidos e ajustes por canal ficam no seu Mac.
- O pular patrocínio vem desligado. Ligado, ele consulta `sponsor.ajay.app` sobre o vídeo aberto. Vão só os 4 primeiros caracteres de um código embaralhado do vídeo, nunca o endereço dele.
- O título original é pedido ao próprio YouTube, sobre os vídeos da página, sem sua conta nem cookies. Dá pra desligar nos Ajustes.
- O Sem isca vem ligado. Ele pede a `sponsor.ajay.app` os títulos do DeArrow pros vídeos da página, também só com os 4 primeiros caracteres de um código embaralhado. Maiúsculas e emoji saem no seu Mac mesmo. Dá pra desligar nos Ajustes.
- A lista do que você já viu aqui fica no seu Mac.

## Como é feito

| Arquivo | O que tem |
|---|---|
| `Sources/main.swift` | Janela, barra e abas |
| `Sources/Player.swift` | Player, miniplayer, fila e ajustes |
| `Sources/Groups.swift` | Grupos, memória por canal, palavras escondidas, patrocínio |
| `Sources/CalmTitles.swift` | Títulos originais e calmos, vídeos já vistos |
| `Sources/Links.swift` | Links do YouTube vindos de outros apps |
| `Sources/Shortcuts.swift` | Atalhos de teclado |
| `Sources/Backup.swift` | Exportar e importar |
| `Sources/Menus.swift`, `Sources/Guide.swift` | Menus do botão direito e o guia |
| `Sources/Strings.swift` | Todos os textos, em três línguas |
| `web/style.css`, `web/page.js` | Visual e regras aplicados na página |

O YouTube muda o site de tempos em tempos. Quando algo quebrar, o conserto costuma estar em `web/`.

Pra traduzir pra outra língua, é só acrescentar uma coluna em `Sources/Strings.swift`. O texto em português é a chave de cada linha.

## Créditos

- Feito em cima do [Brisa](https://github.com/pinhoco/Brisa) do pinhoco (MIT), com o histórico dele guardado neste repositório.
- Os trechos de patrocínio vêm do [SponsorBlock](https://sponsor.ajay.app/) e os títulos da comunidade vêm do [DeArrow](https://dearrow.ajay.app/), os dois com licença [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
- As imagens mostram [Big Buck Bunny](https://peach.blender.org/), © Blender Foundation, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), e o canal do Blender.

## Licença

[MIT](LICENSE)
