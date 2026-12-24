<h1><img src="docs/hero.png" alt="Unfeed. O YouTube sem o barulho. Um app pequeno e nativo pro seu Mac, grátis e de código aberto."></h1>

<p>
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><b>Baixar</b></a> &nbsp;&nbsp;
  <a href="#instalar">Instalar</a> &nbsp;&nbsp;
  <a href="docs/GUIDE.pt-BR.md">Guia</a> &nbsp;&nbsp;
  <a href="#perguntas">Perguntas</a> &nbsp;&nbsp;
  <a href="README.md">English</a>
</p>

O Unfeed abre o YouTube numa janela própria do Mac e deixa de fora Shorts, Joguinhos, postagens e Hype. Suas inscrições, playlists e histórico estão todos lá, porque é a sua conta do YouTube.

Ele é escrito em Swift e usa o motor de páginas que já vem no macOS. O download tem 2,2 MB.

## Continue vendo enquanto navega

![Página de um canal no Unfeed, com um vídeo tocando no canto de baixo](docs/miniplayer.png)

Abra outra página e o vídeo vai pro canto. Saia do app e ele flutua por cima das outras janelas. Quando terminar, clique no X.

## Separe seus canais em grupos

![Criando um grupo chamado Space com quatro canais marcados](docs/groups.png)

Marque os canais, dê um nome, e o grupo vira filtro no topo das suas inscrições. Na mesma página dá pra buscar, ordenar e cancelar inscrição.

## Vá direto pra parte que interessa

![Capítulos em lista do lado de um vídeo do Blender](docs/chapters.png)

Os capítulos abrem em lista do lado do vídeo. A velocidade e os pulos de 10 segundos ficam junto do tempo, sem precisar abrir menu.

## Monte a fila, esconda o que não quer

<table>
  <tr>
    <td width="50%"><img src="docs/queue.png" alt="A fila com seis filmes do Blender, cada um com alça de arrastar e botão de tirar"></td>
    <td width="50%"><img src="docs/settings.png" alt="Ajustes com chaves pra Shorts, títulos com isca, vídeos já vistos e só de membros"></td>
  </tr>
  <tr>
    <td valign="top"><b>A fila fica.</b> Arraste pra mudar a ordem. Feche o app e amanhã ela continua lá.</td>
    <td valign="top"><b>Você escolhe o que some.</b> Dá pra esconder vídeo por palavra, já visto ou só de membros, além de comentários e recomendações.</td>
  </tr>
</table>

## E mais

- **Ajustes por canal.** Um canal em 1,5x, outro com legenda. O Unfeed lembra.
- **Títulos mais calmos.** Sem tradução automática, maiúsculas nem emoji. Com o mouse parado neles, aparece o original.
- **Dublagem e legenda** na língua que você escolher, ligadas sozinhas quando o vídeo está em outra.
- **Pular patrocínio** com o [SponsorBlock](https://sponsor.ajay.app/). Vem desligado.
- **Links do YouTube** do Mail, do Mensagens e de outros apps podem abrir aqui.
- **Menus do botão direito** e **atalhos de teclado** que dá pra trocar.
- **Cópia dos ajustes.** Exporte ajustes, grupos e fila pra um arquivo e importe em outro Mac.
- Em português, inglês e espanhol, com tema claro e escuro.

O [guia](docs/GUIDE.pt-BR.md) mostra cada clique, atalho e ajuste.

## Instalar

O Unfeed funciona no macOS 13 ou mais novo, em Apple Silicon e Intel.

**Com o Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**Na mão**

Baixe o zip da [última versão](https://github.com/lavinialencar/unfeed/releases/latest), abra e mova o Unfeed pra pasta Aplicativos.

**Na primeira vez que abrir**

O macOS vai dizer que não consegue verificar o Unfeed, porque ele não tem a assinatura paga da Apple. Abra os Ajustes do Sistema, depois Privacidade e Segurança, e clique em **Abrir Mesmo Assim**. É uma vez só.

Se preferir, [monte pelo código](CONTRIBUTING.md#build-it) com um comando.

## Perguntas

<details>
<summary><b>Ele bloqueia anúncio?</b></summary>

Não, os anúncios dentro dos vídeos tocam normalmente. O Unfeed só esconde o banner grande do topo do Início e as chamadas do próprio YouTube pro Premium e pra lojinha. Pular patrocínio é outra coisa: pula o trecho pago que o criador gravou dentro do vídeo.
</details>

<details>
<summary><b>É seguro entrar com a minha conta do Google?</b></summary>

O login é feito na página do próprio Google, e a sessão fica guardada no seu Mac pelo macOS. O Unfeed não tem servidor pra onde mandar. Também dá pra usar sem entrar na conta. O código está todo aqui, se quiser conferir.
</details>

<details>
<summary><b>O que sai do meu Mac?</b></summary>

O Unfeed não tem servidor nem contagem de uso. Grupos, fila, canais escondidos e a lista de vídeos vistos ficam no seu Mac. Fora o YouTube e o Google, o app fala com um serviço só:

| Recurso | Consulta | Manda | De fábrica |
|---|---|---|---|
| Sem isca | sponsor.ajay.app | Os 4 primeiros caracteres de um código embaralhado do vídeo | Ligado |
| Pular patrocínio | sponsor.ajay.app | Os 4 primeiros caracteres de um código embaralhado do vídeo | Desligado |

O título original é pedido ao YouTube, sem sua conta nem cookies. Os três têm chave nos Ajustes.
</details>

<details>
<summary><b>Dá pra baixar vídeo?</b></summary>

Não, e não está nos planos.
</details>

<details>
<summary><b>Algo parece quebrado. E agora?</b></summary>

O YouTube muda o site de tempos em tempos, e algumas contas recebem a mudança antes. [Abra um aviso](https://github.com/lavinialencar/unfeed/issues/new/choose) com uma foto da tela e a versão do seu macOS. Pode ser em português.
</details>

## Contribuir

Aviso de erro, ideia e código são bem-vindos. O [CONTRIBUTING.md](CONTRIBUTING.md), em inglês, mostra como montar o app e onde fica cada parte.

## Créditos

O Unfeed começou do [Brisa](https://github.com/pinhoco/Brisa) do pinhoco, com licença MIT, e guarda o histórico dele neste repositório. Os trechos de patrocínio vêm do [SponsorBlock](https://sponsor.ajay.app/) e os títulos da comunidade vêm do [DeArrow](https://dearrow.ajay.app/), os dois com licença [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

O filme das imagens é o [Spring](https://studio.blender.org/projects/spring/), do Blender Studio, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). As outras capas e fotos de canal são dos seus criadores.

O Unfeed é um app não oficial. Não é afiliado, apoiado nem patrocinado pelo YouTube ou pelo Google. YouTube é marca do Google LLC.

[Licença MIT](LICENSE)
