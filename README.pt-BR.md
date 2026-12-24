<h1><img src="docs/hero.png" alt="Unfeed. O YouTube sem o barulho. Um app pequeno e nativo pro seu Mac, grátis e de código aberto."></h1>

<p>
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><b>Baixar</b></a> &nbsp;&nbsp;
  <a href="#instalar">Instalar</a> &nbsp;&nbsp;
  <a href="docs/GUIDE.pt-BR.md">Guia</a> &nbsp;&nbsp;
  <a href="#perguntas">Perguntas</a> &nbsp;&nbsp;
  <a href="README.md">English</a>
</p>

O Unfeed abre o YouTube numa janela própria do Mac e tira quase tudo o que o YouTube põe entre você e o vídeo. Suas inscrições, playlists e histórico estão todos lá, porque é a sua conta do YouTube.

Ele é escrito em Swift e usa o motor de páginas que já vem no macOS. O download tem uns 2 MB.

## Uma fila que não some

![A fila aberta por cima de um filme do Blender, com mais seis filmes esperando](docs/queue.png)

Clique no botão de fila em qualquer capa e o vídeo entra no fim da lista. Arraste pra mudar a ordem, clique no X pra tirar. Quando um vídeo acaba, o próximo começa.

A fila fica salva quando você fecha o app e continua lá quando abre de novo.

## Seus canais em grupos

![Criando um grupo chamado Space com quatro canais marcados](docs/groups.png)

Marque os canais, dê um nome, e o grupo vira filtro no topo das suas inscrições. No grupo da imagem, só aparece vídeo de espaço. Na mesma página dá pra buscar, ordenar e cancelar inscrição.

## YouTube Music na mesma janela

![YouTube Music aberto numa aba própria dentro do Unfeed](docs/music.png)

A música tem aba própria, do lado das suas inscrições, e você não precisa de outro app nem de uma aba no navegador.

## Só os vídeos

![Um filme do Blender sem comentários nem sugestões em volta, e as chaves que escondem cada coisa](docs/clean.png)

**Já vem sem**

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

![Canal do Blender Studio no Unfeed, com um filme tocando no canto de baixo](docs/miniplayer.png)

Abra outra página e o vídeo vai pro canto. Saia do app e ele flutua por cima das outras janelas.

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

Os filmes das imagens são do [Blender Studio](https://studio.blender.org/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): Project Gold, Singularity e Caminandes 3. As outras capas e fotos de canal são dos seus criadores.

O Unfeed é um app não oficial. Não é afiliado, apoiado nem patrocinado pelo YouTube ou pelo Google. YouTube é marca do Google LLC.

[Licença MIT](LICENSE)
