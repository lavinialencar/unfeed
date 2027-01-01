<h1><img src="docs/hero.png" alt="Unfeed. O YouTube sem o barulho. Um app nativo pro Mac com bloqueador de anúncios embutido, grátis e de código aberto."></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-pt-dark.png"><img src="docs/buttons/download-pt.png" height="40" alt="Baixar pro Mac"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-pt-dark.png"><img src="docs/buttons/website-pt.png" height="40" alt="Site"></picture></a>&nbsp;
  <a href="#instalar"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-pt-dark.png"><img src="docs/buttons/install-pt.png" height="40" alt="Instalar"></picture></a>&nbsp;
  <a href="docs/GUIDE.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-pt-dark.png"><img src="docs/buttons/guide-pt.png" height="40" alt="Guia"></picture></a>&nbsp;
  <a href="#perguntas"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-pt-dark.png"><img src="docs/buttons/questions-pt.png" height="40" alt="Perguntas"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

O Unfeed abre o YouTube numa janela própria do Mac, **com bloqueador de anúncios embutido**, e tira quase tudo o que o YouTube põe entre você e o vídeo. Suas inscrições, playlists e histórico estão todos lá, porque é a sua conta do YouTube.

Ele é escrito em Swift e usa o motor de páginas que já vem no macOS. O download tem uns 11 MB, e quase tudo isso é o bloqueador de anúncios.

[![Assista à demonstração, 103 segundos com som. A página cheia do YouTube ao lado do mesmo vídeo no Unfeed](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[Assista à demonstração](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7), 103 segundos, em inglês. Ela começa no Início do YouTube e termina no Unfeed. Tem mais no [site](https://lavinialencar.com.br/lab/unfeed/).

## Uma fila que não some

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-pt.gif" alt="A fila abre por cima de um vídeo, um vídeo é arrastado pro topo, o app fecha e a fila continua lá na quinta-feira"></picture>

Clique no botão de fila em qualquer capa e o vídeo entra no fim da lista. Arraste pra mudar a ordem, clique no X pra tirar. Quando um vídeo acaba, o próximo começa.

A fila fica salva quando você fecha o app e continua lá quando abre de novo.

## Bloqueador de anúncios embutido

![Bloqueador de anúncios embutido. A chave Block ads dos ajustes do app, ligada](docs/adblock.png)

O [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) vem dentro do app e já está ligado na primeira vez que você abre, sem extensão pra instalar. Ele bloqueia os anúncios dos vídeos e os cartões patrocinados na busca e do lado do vídeo. Uma chave nos Ajustes desliga.

Precisa do macOS 15.4 ou mais novo. [O que saber sobre bloquear anúncio no YouTube](#perguntas).

## Selecione a página inteira

![Quatro vídeos marcados na página de um canal, com a barra pra pôr na fila ou baixar](docs/select.png)

Num canal, nas Inscrições, no Início ou na busca, clique no círculo da capa e siga clicando nas outras. Depois mande tudo pra fila, ou baixe tudo, de uma vez.

## Downloads

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="O menu de três pontinhos abre, Baixar vídeo é clicado e a janela troca entre vídeo, áudio e transcrição"></picture>

Abra os 3 pontinhos de um vídeo, na capa ou embaixo do player, e escolha **Baixar vídeo**. Você decide a qualidade, o formato do arquivo (MP4, MOV, MKV ou WebM) e a pasta. Pra levar só o som, tem M4A, MP3, WAV e Opus. Uma lista mostra o andamento e acha o arquivo. O mesmo menu salva a capa e a transcrição, em texto corrido, texto com o tempo ou legenda SRT.

Os downloads usam o [yt-dlp](https://github.com/yt-dlp/yt-dlp) e o [ffmpeg](https://ffmpeg.org), dois programas gratuitos que não vêm com o Unfeed. Se faltarem, ele oferece instalar. [O que dá pra baixar](#perguntas).

## Seus canais em grupos

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="Canais entram num grupo chamado Space, o grupo é criado e as Inscrições mostram só os vídeos dele"></picture>

Comece pelas Inscrições ou pela página Canais. Marque os canais, dê um nome, e o grupo vira filtro no topo das Inscrições. Clicou em Space, só aparecem os vídeos dos seus canais de espaço. Na página Canais também dá pra buscar, ordenar e cancelar inscrição.

## YouTube Music na mesma janela

![YouTube Music aberto numa aba própria dentro do Unfeed](docs/music.png)

A música tem aba própria, do lado das suas inscrições, e você não precisa de outro app nem de uma aba no navegador.

## Só os vídeos

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="As chaves de comentários e de sugestões são desligadas uma a uma, e cada parte some da página do vídeo"></picture>

**Já vem sem**

- Anúncios
- Shorts
- Joguinhos, postagens, enquetes e as outras faixas que o YouTube põe no meio do Início
- A faixa "Mais relevantes" das Inscrições, então seus canais aparecem por data
- Os botões Seja membro, Hype e Valeu

**Você decide, com uma chave pra cada**

- Comentários
- Vídeos sugeridos do lado do player
- Vídeos já vistos e vídeos só de membros
- Qualquer vídeo com uma palavra que você escolher no título

## Continue vendo enquanto navega

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="Um vídeo está tocando, a página volta pro canal do Kurzgesagt e o vídeo continua no canto de baixo"></picture>

Abra outra página e o vídeo vai pro canto. Cubra a janela com outro app e ele flutua por cima.

## E mais

- **Ajustes por canal.** Um canal em 1,5x, outro com legenda. O Unfeed lembra.
- **Títulos mais calmos.** Sem tradução automática, maiúsculas nem emoji. Com o mouse parado neles, aparece o original.
- **Dublagem e legenda** na língua que você escolher, ligadas sozinhas quando o vídeo está em outra.
- **Pular patrocínio** com o [SponsorBlock](https://sponsor.ajay.app/). Vem desligado.
- **Links do YouTube** do Mail, do Mensagens e de outros apps podem abrir aqui.
- **Menus do botão direito** e **atalhos de teclado** que dá pra trocar.
- **Cópia dos ajustes.** Exporte ajustes, grupos e fila pra um arquivo e importe em outro Mac.
- Em 10 idiomas: português, inglês, espanhol, alemão, francês, italiano, japonês, coreano e chinês (simplificado e tradicional). Com tema claro e escuro.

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

O macOS vai dizer que não consegue verificar o Unfeed, porque ele não tem a assinatura paga da Apple. Clique em **OK**, abra os Ajustes do Sistema, depois Privacidade e Segurança, e clique em **Abrir Mesmo Assim**. Confirme na janela que aparece. É uma vez só.

![Três passos: abra o Unfeed e clique em OK, clique em Abrir Mesmo Assim em Privacidade e Segurança, depois clique em Abrir Mesmo Assim de novo pra confirmar](docs/first-open-pt.png)

[Veja a instalação](https://youtu.be/NSVKKwv9Ins) num vídeo de 1 minuto.

Depois o Unfeed pergunta o que você quer ver, e você entra com o Google ou usa sem conta.

Se preferir, [monte pelo código](CONTRIBUTING.md#build-it) com um comando.

## Perguntas

<details>
<summary><b>Ele bloqueia anúncio?</b></summary>

Sim. O [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) vem dentro do app e já ligado. Ele precisa do macOS 15.4 ou mais novo. Nas versões anteriores o resto funciona, mas os anúncios tocam.

Pra desligar, abra os Ajustes e use a chave **Bloquear anúncios**.

O YouTube percebe quando tem bloqueador ligado e mostra um aviso sobre interrupções, que o Unfeed esconde. Se um dia os vídeos começarem a travar, desligue a chave e veja se tem versão nova. Os filtros vêm junto com o app, e toda segunda sai uma versão nova se o uBlock tiver filtros mais recentes. Bloquear anúncio vai contra os termos do YouTube, e o criador não ganha pelo anúncio que você não viu.

Pular patrocínio é outra coisa: pula o trecho pago que o criador gravou dentro do vídeo.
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
<summary><b>Dá pra baixar qualquer vídeo?</b></summary>

Baixe o que é seu, o que tem licença que permite, como a Creative Commons, ou o que o criador liberou. Os termos do YouTube não permitem baixar os outros, e a responsabilidade pelo que você guarda é sua.

O Unfeed chama o yt-dlp instalado no seu Mac, sem a sua conta. Vídeo privado, só de membros ou com restrição de idade não baixa. Se um dia os downloads pararem, atualize com `brew upgrade yt-dlp`.
</details>

<details>
<summary><b>Algo parece quebrado. E agora?</b></summary>

O YouTube muda o site de tempos em tempos, e algumas contas recebem a mudança antes. [Abra um aviso](https://github.com/lavinialencar/unfeed/issues/new/choose) com uma foto da tela e a versão do seu macOS. Pode ser em português.
</details>

## Ajude a melhorar

Cuido do Unfeed sozinha, então toda sugestão, aviso de erro e pull request ajuda.

| Você quer | Faça assim |
|---|---|
| Sugerir algo, grande ou pequeno | [Mande uma ideia](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml). Não precisa saber programar |
| Avisar que algo quebrou ou está lento | [Abra um aviso](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) com os passos e a versão do macOS. Pode ser em português |
| Mexer no código | Abra um pull request. Conserto pequeno não precisa de aviso antes |
| Colocar o seu idioma | Copie o [`Strings-en.swift`](Sources/Strings-en.swift) e traduza. Todos os textos do app ficam ali |

Aviso de lentidão ajuda muito: diga qual página demorou e quantas abas estavam carregadas. O [CONTRIBUTING.md](CONTRIBUTING.md), em inglês, mostra como montar o app, onde fica cada parte e onde a ajuda faz mais falta.

## Créditos

O Unfeed começou do [Brisa](https://github.com/pinhoco/Brisa) do pinhoco, com licença MIT, e guarda o histórico dele neste repositório. Os trechos de patrocínio vêm do [SponsorBlock](https://sponsor.ajay.app/) e os títulos da comunidade vêm do [DeArrow](https://dearrow.ajay.app/), os dois com licença [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Quem bloqueia os anúncios é o [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home), do Raymond Hill e colaboradores. É um programa separado, incluído sem mudança, com licença [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt), e o código dele está em [gorhill/uBlock](https://github.com/gorhill/uBlock).

A narração da demonstração é de uma voz sintética, a [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). A música é [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/), do DELOSound, no Pixabay.

Os vídeos das imagens e da demonstração são do [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) e da [NASA Goddard](https://www.youtube.com/@NASAGoddard), que não têm ligação com este projeto. Vídeos, capas e fotos de canal são dos seus criadores.

O Unfeed é um app não oficial. Não é afiliado, apoiado nem patrocinado pelo YouTube ou pelo Google. YouTube é marca do Google LLC.

[Licença MIT](LICENSE), menos o uBlock Origin Lite, como explicado acima.
