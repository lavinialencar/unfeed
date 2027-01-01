<h1><img src="docs/hero.png" alt="Unfeed。YouTube，少了雜音。內建廣告封鎖的 Mac 原生 App。免費且開放原始碼。"></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-zhHant-dark.png"><img src="docs/buttons/download-zhHant.png" height="40" alt="下載 Mac 版"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-zhHant-dark.png"><img src="docs/buttons/website-zhHant.png" height="40" alt="網站"></picture></a>&nbsp;
  <a href="#安裝"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-zhHant-dark.png"><img src="docs/buttons/install-zhHant.png" height="40" alt="安裝"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-zhHant-dark.png"><img src="docs/buttons/guide-zhHant.png" height="40" alt="指南"></picture></a>&nbsp;
  <a href="#常見問題"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-zhHant-dark.png"><img src="docs/buttons/questions-zhHant.png" height="40" alt="常見問題"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
</p>

Unfeed 以專屬的 Mac 視窗開啟 YouTube，**內建廣告封鎖功能**，並去除了 YouTube 塞在你與影片之間的大部分干擾。你的訂閱內容、播放清單與觀看記錄全都找得到，因為這就是你自己的 YouTube 帳號。

它是用 Swift 編寫的，並使用 macOS 原生內建的網頁引擎。下載大小約 11 MB，其中大部分是廣告封鎖元件。

[![觀看示範影片，103 秒有聲。一樣的影片，更少的 YouTube：擁擠的 YouTube 頁面旁顯示 Unfeed 中的相同影片](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[觀看示範影片](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)，103 秒。從 YouTube 首頁開始，在 Unfeed 中結束。更多內容請見[網站](https://lavinialencar.com.br/en/lab/unfeed/)（英文）。

## 隨時保留的佇列

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="佇列在影片上方開啟，將影片拖曳至最上方，結束 App，星期四打開時佇列依然存在"></picture>

點一下任一縮圖上的佇列按鈕，影片就會加入清單末端。拖曳來重新排序，點一下 X 移除。當一部影片結束時，下一部就會開始。

佇列會在結束 App 時儲存，因此下次開啟 App 時它依然存在。

## 內建廣告封鎖

![內建廣告封鎖功能。App 設定中的「封鎖廣告」開關已開啟](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) 內建於 App 中，且在你首次開啟時即會啟用，無需安裝任何擴充功能。它會封鎖影片廣告、搜尋結果中以及影片旁邊的贊助卡片。透過設定中的一個開關即可將其關閉。

它需要 macOS 15.4 或更新版本。[關於在 YouTube 上封鎖廣告的注意事項](#常見問題)。

## 選取整頁

![頻道頁面上選取了四部影片，帶有用於加入佇列或下載的工具列](docs/select.png)

在任何頻道、訂閱內容、首頁或搜尋結果中，點一下縮圖上的圓圈並繼續點選其他影片。接著即可一次將所有內容加入佇列或下載。

## 下載

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="開啟三點選單，點選下載影片，視窗在影片、音訊和逐字稿之間切換"></picture>

開啟影片的 三點選單（位於縮圖上或播放器下方），然後選擇**下載影片…**。選擇畫質、檔案格式（MP4、MOV、MKV 或 WebM）與檔案夾。若只要音訊，則有 M4A、MP3、WAV 與 Opus。下載清單會顯示進度並為你找出檔案。相同的選單也能儲存縮圖與轉錄稿（可選擇純文字、帶時間的文字或 SRT 字幕）。

下載功能使用 [yt-dlp](https://github.com/yt-dlp/yt-dlp) 與 [ffmpeg](https://ffmpeg.org)，這兩個免費程式未隨 Unfeed 附帶。如果找不到它們，App 會提供安裝選項。[你可以下載的內容](#常見問題)。

## 將你的頻道分組

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="將頻道加入名為 Space 的群組並建立，訂閱頁面只顯示該群組的影片"></picture>

從訂閱內容或頻道頁面開始。選取頻道、命名群組，它就會變成訂閱內容頂端的一個篩選條件。點一下 Space，你就只會看到來自你太空頻道的影片。頻道頁面也支援搜尋、排序與取消訂閱。

## 在同一個視窗中使用 YouTube Music

![YouTube Music 在 Unfeed 內部的專屬分頁中開啟](docs/music.png)

音樂擁有自己的分頁，就在訂閱內容旁邊，因此你不需要額外使用第二個 App 或瀏覽器分頁。

## 只保留影片

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="依序關閉留言和推薦的開關，對應的部分從影片頁面消失"></picture>

**一開始就移除**

- 廣告
- Shorts
- Playables、貼文、投票以及 YouTube 放在首頁中間的其他區塊
- 訂閱內容中的「最具相關性」欄位，讓你的頻道依日期排列
- 加入、Hype 與 Super Thanks 按鈕

**由你決定，每個項目皆有獨立開關**

- 留言
- 播放器旁邊的建議影片
- 你看過的影片，以及會員專屬影片
- 標題中包含你所選特定字詞的任何影片

## 瀏覽時持續觀看

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="影片播放時返回 Kurzgesagt 頻道頁面，影片繼續在下方角落播放"></picture>

開啟另一個頁面，影片就會移至角落。用另一個 App 覆蓋視窗，它就會浮動在最上方。

## 其他功能

- **各頻道的獨立設定。** 以 1.5 倍速觀看某個頻道，並為另一個頻道開啟字幕。Unfeed 會記住這些設定。
- **更平實的標題。** 沒有自動翻譯、沒有全大寫、沒有 emoji。滑鼠懸停即可檢視原始標題。
- **你所選語言的配音與字幕**，當影片為其他語言時會自動開啟。
- **使用 [SponsorBlock](https://sponsor.ajay.app/) 略過贊助片段。** 預設為關閉，直到你手動開啟。
- **YouTube 連結**可從「郵件」、「訊息」和其他 App 直接在此開啟。
- **右鍵選單**與可自訂的**快速鍵**。
- **備份。** 將你的設定、群組與佇列匯出至檔案，並在另一台 Mac 上匯入。
- 支援 10 種語言：英語、德語、西班牙語、法語、義大利語、葡萄牙語、日語、韓語，以及簡體與繁體中文。具備淺色與深色主題。

[指南（英文）](docs/GUIDE.md)涵蓋了每一次點按、快速鍵與設定。

## 安裝

Unfeed 適用於 macOS 13 或更新版本，支援 Apple Silicon 與 Intel 處理器。

**使用 Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**手動安裝**

從[最新版本](https://github.com/lavinialencar/unfeed/releases/latest)下載 zip 檔案，解壓縮後將 Unfeed 移至「應用程式」。

**第一次開啟時**

macOS 會顯示無法驗證 Unfeed，因為該 App 沒有 Apple 的付費簽章。請點一下**完成**，打開系統設定，接著前往隱私權與安全性，然後點一下**強制打開**。在跳出的視窗中確認。這個步驟只需要做一次。

![三個步驟：打開 Unfeed 並點一下完成，在隱私權與安全性中點一下強制打開，然後再次點一下強制打開以進行確認](docs/first-open-en.png)

[觀看安裝影片](https://youtu.be/2oCdQ8iv2Ys)（1 分鐘，英文）。

接著 Unfeed 會詢問你想看什麼內容，並允許你使用 Google 帳號登入或在不使用帳號的情況下使用。

如果你願意，可以用一行指令[從原始碼建置](CONTRIBUTING.md#build-it)。

## 常見問題

<details>
<summary><b>它會封鎖廣告嗎？</b></summary>

會。[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) 內建在 App 中，且預設為開啟狀態。這需要 macOS 15.4 或更新版本。在較舊的版本上，其他功能都能正常運作，但廣告還是會播放。

若要關閉此功能，請打開設定並使用**封鎖廣告**開關。

YouTube 可以偵測到封鎖器是否開啟，並顯示關於干擾的通知，Unfeed 會將其隱藏。如果影片有一天開始出現卡頓，請關閉開關並檢查更新，因為過濾器會隨 App 一起更新。封鎖廣告違反了 YouTube 的條款，而且創作者無法從你沒看見的廣告中獲得收益。

略過贊助片段是不同的功能：它會跳過創作者在影片中錄製的付費片段。
</details>

<details>
<summary><b>登入我的 Google 帳號安全嗎？</b></summary>

你是在 Google 自己的頁面上登入，且工作階段是由 macOS 儲存在你的 Mac 上。Unfeed 沒有可傳送資料的伺服器。你也可以在未登入的情況下使用 App。如果你想檢查，程式碼全部都在這裡。
</details>

<details>
<summary><b>有哪些資料會離開我的 Mac？</b></summary>

Unfeed 沒有伺服器，也沒有分析功能。你的群組、佇列、隱藏頻道和觀看清單都會留在你的 Mac 上。除了 YouTube 和 Google 之外，App 只會與一個服務進行通訊：

| 功能 | 請求對象 | 傳送內容 | 預設值 |
|---|---|---|---|
| 不要誘餌式標題 | sponsor.ajay.app | 影片 ID 雜湊值的前 4 個字元 | 開啟 |
| 略過贊助片段 | sponsor.ajay.app | 影片 ID 雜湊值的前 4 個字元 | 關閉 |

原始標題來自 YouTube，請求時不會帶上你的帳號或 Cookie。這三項功能在設定中都有各自的開關。
</details>

<details>
<summary><b>我可以下載任何影片嗎？</b></summary>

請下載屬於你的影片、具有允許下載授權的影片（例如創用 CC），或是創作者允許你保留的影片。YouTube 的條款不允許下載其他影片，你必須自行承擔所儲存內容的責任。

Unfeed 會呼叫安裝在你 Mac 上的 yt-dlp，且不會使用你的帳號。私人影片、會員專屬影片和年齡限制影片無法下載。如果下載功能停止運作，請使用 `brew upgrade yt-dlp` 進行更新。
</details>

<details>
<summary><b>某些東西看起來壞掉了。現在該怎麼辦？</b></summary>

YouTube 會不定期更改其網站，有些帳號會優先收到變更。請[提交問題回報](https://github.com/lavinialencar/unfeed/issues/new/choose)，並附上截圖和你的 macOS 版本。
</details>

## 協助讓它變得更好

我是一個人維護 Unfeed，所以每一個建議、錯誤回報和 Pull Request 都很有幫助。

| 你想 | 請這樣做 |
|---|---|
| 提供任何大小的建議 | [傳送點子](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml)。不需要程式碼 |
| 回報損壞或緩慢的問題 | [回報錯誤](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml)，並附上步驟和你的 macOS 版本 |
| 修改程式碼 | 提交 Pull Request。小型的修正不需要先建立問題 |
| 新增你的語言 | 複製 [`Strings-en.swift`](Sources/Strings-en.swift) 並進行翻譯。App 的所有文字都放在那裡 |

速度回報特別有用：請說明哪一個頁面很慢，以及你載入了多少分頁。[CONTRIBUTING.md](CONTRIBUTING.md) 說明了如何建置 App、程式碼的各個部分放在哪裡，以及哪些地方最需要協助。

## 鳴謝

Unfeed 源自 pinhoco 的 [Brisa](https://github.com/pinhoco/Brisa)，採用 MIT 授權條款，並在此儲存庫中保留其歷史紀錄。贊助片段來自 [SponsorBlock](https://sponsor.ajay.app/)，社群標題來自 [DeArrow](https://dearrow.ajay.app/)，兩者皆採用 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) 授權。

廣告由 Raymond Hill 與貢獻者所開發的 [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) 進行封鎖。這是一個獨立程式，以未修改的形式包含在 [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt) 授權下，其原始碼位於 [gorhill/uBlock](https://github.com/gorhill/uBlock)。

展示影片由合成語音 [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M) 旁白。音樂為 Pixabay 上 DELOSound 的 [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/)。

圖片與展示中的影片來自 [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) 與 [NASA Goddard](https://www.youtube.com/@NASAGoddard)，他們與本專案無任何關係。影片、縮圖、封面與頻道圖片均歸其創作者所有。

Unfeed 是一個非官方 App。它未附屬於 YouTube 或 Google，也未獲得其背書或贊助。YouTube 是 Google LLC 的商標。

[MIT 授權條款](LICENSE)，uBlock Origin Lite 除外（如上所述）。
