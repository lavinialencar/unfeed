<h1><img src="docs/hero.png" alt="Unfeed。ノイズのないYouTube。広告ブロックを内蔵したMacネイティブアプリ。無料のオープンソース。"></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-ja-dark.png"><img src="docs/buttons/download-ja.png" height="40" alt="Mac版をダウンロード"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-ja-dark.png"><img src="docs/buttons/website-ja.png" height="40" alt="ウェブサイト"></picture></a>&nbsp;
  <a href="#インストール"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-ja-dark.png"><img src="docs/buttons/install-ja.png" height="40" alt="インストール"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-ja-dark.png"><img src="docs/buttons/guide-ja.png" height="40" alt="ガイド"></picture></a>&nbsp;
  <a href="#よくある質問"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-ja-dark.png"><img src="docs/buttons/questions-ja.png" height="40" alt="よくある質問"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeedは、Mac専用のウインドウでYouTubeを開けるアプリです。**広告ブロック機能が最初から組み込まれており**、YouTubeが動画とあなたの間に表示する余計なものをほとんど排除します。あなたの登録チャンネル、再生リスト、視聴履歴はそのまま利用できます。ご自身のYouTubeアカウントを使うからです。

Swiftで書かれており、macOSに標準搭載されているウェブエンジンを使用しています。アプリのサイズは約11MBで、そのほとんどが広告ブロック機能のデータです。

[![デモを見る、103秒、音声あり。要素の多いYouTubeのページと、Unfeedで開いた同じ動画の比較](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[デモを見る](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)（103秒間）。YouTubeのホーム画面から始まり、Unfeedの画面で終わります。詳しくは[ウェブサイト](https://lavinialencar.com.br/en/lab/unfeed/)（英語）をご覧ください。

## 残り続けるキュー

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="動画の上でキューを開き、動画を先頭にドラッグし、アプリを終了しても、木曜日にキューが残っている"></picture>

任意のサムネイルにあるキューボタンをクリックすると、動画がリストの最後尾に追加されます。ドラッグして順番を並び替えたり、Xボタンをクリックして削除したりできます。1本の動画が終わると、次の動画が自動で始まります。

キューはアプリを終了しても保存されるため、次にアプリを開いたときにもそのまま残っています。

## 広告ブロック機能を内蔵

![広告ブロック内蔵。アプリの設定にある「広告をブロック」がオンの状態](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home)がアプリに内蔵されており、追加の拡張機能をインストールしなくても、初めて開いたときから有効になっています。動画広告や、検索結果および動画の横に表示されるスポンサーカードをブロックします。設定からスイッチを1つ切り替えるだけで、無効にすることもできます。

macOS 15.4以降が必要です。[YouTubeでの広告ブロックに関する注意点](#よくある質問)。

## ページ全体を一括選択

![チャンネルページで4本の動画を選択し、キューへの追加やダウンロードのバーが出ている](docs/select.png)

チャンネルページ、登録チャンネル、ホーム、検索結果など、どこでもサムネイルの丸印をクリックしていくだけで複数の動画を選択できます。その後、まとめてキューに追加したりダウンロードしたりできます。

## ダウンロード

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="3点メニューを開いて動画のダウンロードを選び、ウインドウで動画、音声、文字起こしを切り替える"></picture>

動画のサムネイル上やプレーヤーの下にある3点リーダーメニューを開き、**動画をダウンロード**を選びます。画質、ファイル形式（MP4、MOV、MKV、WebM）、保存先フォルダを指定します。音声のみの場合は、M4A、MP3、WAV、Opusを選べます。ダウンロードリストで進捗状況を確認でき、完了したファイルの場所もすぐに分かります。同じメニューから、サムネイルの保存や、文字起こし（プレーンテキスト、タイムスタンプ付きテキスト、SRT字幕）の保存も行えます。

ダウンロードには[yt-dlp](https://github.com/yt-dlp/yt-dlp)と[ffmpeg](https://ffmpeg.org)を使用します。これらはUnfeedには同梱されていない無料のプログラムです。もしインストールされていなければ、自動でインストールを提案します。[ダウンロードできるものについて](#よくある質問)。

## チャンネルをグループで整理

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="「Space」というグループにチャンネルを追加して作成すると、登録チャンネルにそのグループの動画だけが表示される"></picture>

登録チャンネルまたはチャンネルページから始めます。チャンネルを選んでグループに名前を付けると、登録チャンネルの上部にフィルターとして表示されます。例えば「Space」をクリックすると、宇宙関連のチャンネルの動画だけが表示されます。チャンネルページでは、検索、並び替え、登録解除も行えます。

## YouTube Musicも同じウインドウで

![Unfeed内の専用タブで開いたYouTube Music](docs/music.png)

登録チャンネルの隣にYouTube Music専用のタブがあるため、別のアプリやブラウザのタブを開く必要はありません。

## 動画だけを表示

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="コメントとおすすめのスイッチを順番にオフにすると、それぞれが動画ページから消える"></picture>

**最初から表示されないもの**

- 広告
- Shorts（ショート動画）
- Playables、投稿、アンケート、その他YouTubeがホーム画面に挟み込む要素
- 登録チャンネルにある「最も関連性の高い」セクション（日付順でチャンネルの動画を確認できます）
- メンバーになる、Hype、Super Thanksボタン

**スイッチで自由に切り替えられるもの**

- コメント
- プレーヤーの横に表示されるおすすめ動画
- 視聴済み動画、およびメンバー限定動画
- タイトルに指定したワードが含まれる動画

## ブラウジング中も動画を見続ける

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="動画の再生中にKurzgesagtのチャンネルへ戻っても、動画は下の隅で再生され続ける"></picture>

別のページを開くと、動画が隅に移動します。他のアプリでウインドウが隠れると、動画だけが手前に浮かんで表示されます。

## その他の機能

- **チャンネルごとの設定。** あるチャンネルは1.5倍速で再生し、別のチャンネルは字幕付きで再生するといった設定をUnfeedが記憶します。
- **落ち着いたタイトル。** 自動翻訳、大文字だけの表記、絵文字を取り除きます。マウスオーバーすると元のタイトルを確認できます。
- **吹き替えと字幕。** お好みの言語を設定しておくと、動画が外国語の場合に自動で有効になります。
- **スポンサー部分のスキップ。** [SponsorBlock](https://sponsor.ajay.app/)に対応しています。有効にするまではオフになっています。
- **YouTubeリンクの連携。** メールやメッセージなどのアプリからYouTubeのリンクをUnfeedで開くことができます。
- **右クリックメニューとキーボードショートカット。** カスタマイズ可能です。
- **バックアップ。** 設定、グループ、キューをファイルに書き出し、別のMacに読み込ませることができます。
- 10言語に対応: 英語、ドイツ語、スペイン語、フランス語、イタリア語、ポルトガル語、日本語、韓国語、中国語（簡体字・繁体字）。ライトとダークのテーマがあります。

すべてのクリック操作、ショートカット、設定については[ガイド（英語）](docs/GUIDE.md)をご覧ください。

## インストール

UnfeedはmacOS 13以降（Apple SiliconおよびIntel）で動作します。

**Homebrewを使用する場合**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**手動でインストールする場合**

[最新のリリース](https://github.com/lavinialencar/unfeed/releases/latest)からzipファイルをダウンロードして解凍し、Unfeedアプリをアプリケーションフォルダに移動します。

**初めて開くとき**

Appleの有料署名が付いていないアプリのため、macOSからUnfeedを確認できないという警告が表示されます。**完了**をクリックし、システム設定の「プライバシーとセキュリティ」を開き、**このまま開く**をクリックします。確認ウインドウが表示されるので、そこで続行を許可します。この作業は初回のみ必要です。

![3つの手順: Unfeedを開いて「完了」、プライバシーとセキュリティで「このまま開く」、もう一度「このまま開く」で確認](docs/first-open-en.png)

[インストールの手順を動画で見る](https://youtu.be/2oCdQ8iv2Ys)（1分、英語）。

その後、Unfeedが何を表示したいか尋ねてくるので、Googleアカウントでログインするか、アカウントなしで使用するかを選択します。

お好みであれば、1つのコマンドで[ソースコードからビルド](CONTRIBUTING.md#build-it)することも可能です。

## よくある質問

<details>
<summary><b>広告はブロックされますか？</b></summary>

はい。[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home)がアプリに内蔵されており、最初から有効になっています。動作にはmacOS 15.4以降が必要です。古いバージョンではその他の機能はすべて動作しますが、広告は再生されます。

無効にするには、設定を開いて**広告をブロック**のスイッチをオフにしてください。

YouTube側でブロック機能が検知されて中断に関する通知が表示されることがありますが、Unfeed側で非表示にします。動画が途中で止まるようになった場合は、スイッチをオフにしてアップデートを確認してください。フィルターはアプリのアップデートに伴い更新されます。広告のブロックはYouTubeの利用規約に反するものであり、表示されない広告についてはクリエイターの収益になりません。

なお、スポンサー部分のスキップは別機能であり、クリエイターが動画内で言及している有料プロモーションなどのセグメントを飛び越えるものです。
</details>

<details>
<summary><b>Googleアカウントにログインしても安全ですか？</b></summary>

ログインはGoogleの公式ページで行われ、セッション情報はmacOSによってあなたのMac上に保存されます。Unfeedがそれを外部のサーバーに送信することはありません。ログアウトした状態でもアプリを使用できます。コードはすべてこのリポジトリに公開されているため、ご自身で確認いただけます。
</details>

<details>
<summary><b>Macから外部に送信されるデータはありますか？</b></summary>

Unfeedにはサーバーやアナリティクス機能はありません。グループ、キュー、非表示にしたチャンネル、視聴済みリストはすべてあなたのMac内に保存されます。YouTubeとGoogle以外で、アプリが通信するサービスは1つだけです。

| 機能 | 通信先 | 送信されるデータ | デフォルト |
|---|---|---|---|
| 釣りタイトルを抑える | sponsor.ajay.app | 動画IDのハッシュの最初の4文字 | オン |
| スポンサーをスキップ | sponsor.ajay.app | 動画IDのハッシュの最初の4文字 | オフ |

元のタイトルはYouTubeから取得しますが、あなたのアカウントやクッキーは送信されません。これら3つの機能にはそれぞれ設定画面にスイッチがあります。
</details>

<details>
<summary><b>どんな動画でもダウンロードできますか？</b></summary>

ご自身の動画、クリエイティブ・コモンズなどの許可されたライセンスを持つ動画、またはクリエイターが保存を許可している動画をダウンロードしてください。YouTubeの利用規約ではその他の動画のダウンロードは許可されておらず、保存した内容に関する責任はユーザーご自身にあります。

Unfeedはお使いのMacにインストールされているyt-dlpを、アカウントなしで呼び出して使用します。非公開動画、メンバー限定動画、年齢制限付き動画はダウンロードできません。ダウンロードが機能しなくなった場合は、`brew upgrade yt-dlp`でアップデートしてください。
</details>

<details>
<summary><b>表示がおかしいようです。どうすればいいですか？</b></summary>

YouTube側でサイトの仕様が随時変更されるため、一部のアカウントに先行して変更が適用されることがあります。スクリーンショットとmacOSのバージョンを添えて、[issuesに報告](https://github.com/lavinialencar/unfeed/issues/new/choose)してください。
</details>

## 開発への参加

Unfeedは私1人でメンテナンスしているため、機能の提案、バグ報告、プルリクエストなど、あらゆるご協力が大変助けになります。

| やりたいこと | 方法 |
|---|---|
| 小さなことでも機能を提案する | [アイデアを送信する](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml)（コードは不要です） |
| 不具合や動作の遅さを報告する | 手順とmacOSのバージョンを添えて[バグを報告する](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) |
| コードを変更する | プルリクエストを送る（小さな修正であれば、事前にissueを作る必要はありません） |
| 言語を追加する | [`Strings-en.swift`](Sources/Strings-en.swift)をコピーして翻訳する。アプリのすべてのテキストがここにあります |

動作が遅いという報告の際は、どのページで遅くなったか、またタブをいくつ開いていたかを添えていただけると特に役立ちます。[CONTRIBUTING.md](CONTRIBUTING.md)には、アプリのビルド方法、コードの構成、助けを求めている場所などが記載されています。

## クレジット

Unfeedは、pinhoco氏によるMITライセンスの[Brisa](https://github.com/pinhoco/Brisa)をベースに開発されており、このリポジトリにその履歴を引き継いでいます。スポンサーセグメントのデータは[SponsorBlock](https://sponsor.ajay.app/)から、コミュニティによるタイトルは[DeArrow](https://dearrow.ajay.app/)から提供されており、どちらも[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)ライセンスに基づいています。

広告ブロックには、Raymond Hill氏およびコントリビューターによる[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home)を使用しています。これは独立したプログラムであり、無改変の状態で[GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt)のもと同梱されています。ソースコードは[gorhill/uBlock](https://github.com/gorhill/uBlock)にあります。

デモのナレーションには合成音声の[Kokoro](https://huggingface.co/hexgrad/Kokoro-82M)を使用しています。BGMはPixabayのDELOSoundによる[Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/)です。

画像およびデモで使用されている動画は、[Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt)および[NASA Goddard](https://www.youtube.com/@NASAGoddard)によるものです。両者は本プロジェクトと関係ありません。動画、サムネイル、カバー、チャンネル画像はそれぞれのクリエイターに帰属します。

Unfeedは非公式アプリであり、YouTubeやGoogleとは一切提携しておらず、承認・後援も受けていません。YouTubeはGoogle LLCの商標です。

[MITライセンス](LICENSE)。上記のとおり、uBlock Origin Liteは除きます。
