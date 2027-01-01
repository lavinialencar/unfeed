<h1><img src="docs/hero.png" alt="Unfeed。没有喧嚣的 YouTube。内置广告拦截器的 Mac 原生应用。免费且开源。"></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-zh-dark.png"><img src="docs/buttons/download-zh.png" height="40" alt="下载 Mac 版"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-zh-dark.png"><img src="docs/buttons/website-zh.png" height="40" alt="网站"></picture></a>&nbsp;
  <a href="#安装"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-zh-dark.png"><img src="docs/buttons/install-zh.png" height="40" alt="安装"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-zh-dark.png"><img src="docs/buttons/guide-zh.png" height="40" alt="指南"></picture></a>&nbsp;
  <a href="#常见问题"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-zh-dark.png"><img src="docs/buttons/questions-zh.png" height="40" alt="常见问题"></picture></a>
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
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeed 在专属的 Mac 窗口中打开 YouTube，**内置广告拦截器**，并且去掉了 YouTube 放在你和视频之间的绝大部分干扰。你的订阅、播放列表和历史记录都在，因为这就是你自己的 YouTube 账号。

它使用 Swift 编写，并使用 macOS 自带的网页引擎。下载大小约为 11 MB，其中大部分空间都是广告拦截器。

[![观看演示，带声音的 103 秒。同样的视频，更清爽的 YouTube：拥挤的 YouTube 页面旁边是 Unfeed 中的同一个视频](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[观看演示](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)，103 秒。从 YouTube 首页开始，到 Unfeed 结束。更多内容见[网站](https://lavinialencar.com.br/en/lab/unfeed/)（英文）。

## 不会消失的播放队列

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="播放队列在视频上方打开，一个视频被拖到顶部，应用退出，周四时播放队列依然在那里"></picture>

点击任意封面上的播放队列按钮，视频就会进入队列末尾。拖动可重新排序，点击 X 可移除。当一个视频播放完毕时，下一个视频会自动开始。

播放队列会在你退出时保存，所以当你下次打开应用时它依然在。

## 内置广告拦截器

![内置广告拦截器。应用设置中的“拦截广告”开关已开启](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) 内置在应用中，首次打开时即处于开启状态，无需安装任何扩展。它会拦截视频广告以及搜索结果中和视频旁边的赞助卡片。在设置中只需一个开关即可将其关闭。

它需要 macOS 15.4 或更高版本。[关于拦截 YouTube 广告需要了解的事项](#常见问题)。

## 选择整个页面

![频道页面上选中的四个视频，带有用于将其加入队列或下载的栏](docs/select.png)

在任何频道、订阅、首页或搜索结果中，点击封面上的圆圈并继续点击。然后即可一键将所有内容加入播放队列或进行下载。

## 下载

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="打开三点菜单，点击下载视频，窗口在视频、音频和文字稿之间切换"></picture>

打开视频的三点菜单（在封面或播放器下方），然后选择**下载视频**。选择画质、文件格式（MP4、MOV、MKV 或 WebM）以及文件夹。如果只需要音频，有 M4A、MP3、WAV 和 Opus 可选。下载列表会显示进度并为你找到文件。通过同一个菜单还可以保存封面以及文字稿（支持纯文本、带时间戳的文本或 SRT 字幕）。

下载功能使用 [yt-dlp](https://github.com/yt-dlp/yt-dlp) 和 [ffmpeg](https://ffmpeg.org)，这两个免费程序并非 Unfeed 附带。如果缺失，应用会提示你安装它们。[你可以下载哪些内容](#常见问题)。

## 将你的频道分类管理

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="将频道添加到名为“Space”的分组并创建，订阅页面只显示该分组的视频"></picture>

从订阅页面或频道页面开始。选择频道，为分组命名，它就会变成订阅页面顶部的筛选器。例如点击“Space”，就只会看到太空类频道的视频。频道页面还允许你进行搜索、排序和取消订阅。

## 在同一个窗口中畅听 YouTube Music

![YouTube Music 在 Unfeed 内部的专属标签页中打开](docs/music.png)

音乐拥有自己的标签页，紧挨着你的订阅，因此你不需要为此打开第二个应用或浏览器标签页。

## 只留视频

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="依次关闭评论和推荐的开关，对应的部分从视频页面消失"></picture>

**从一开始就移除**

- 广告
- Shorts 短视频
- Playables 小游戏、动态、投票，以及 YouTube 插在首页中间的其他栏目
- 订阅中的“最具相关性”置顶栏，让你按日期查看频道
- 加入会员、Hype 和“感谢”按钮

**由你决定，每个项目都有独立开关**

- 评论
- 播放器旁边的推荐视频
- 你看过的视频以及会员专享视频
- 标题中包含你所选词汇的任何视频

## 边浏览边观看

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="视频播放时返回 Kurzgesagt 频道页面，视频继续在右下角播放"></picture>

打开另一个页面，视频就会移动到角落。用另一个应用盖住窗口时，它会浮在最上方。

## 还有这些功能

- **按频道设置。** 以 1.5 倍速观看某个频道，或开启字幕观看另一个频道。Unfeed 会记住这些设置。
- **更清爽的标题。** 没有自动翻译，没有全大写字母，没有表情符号。悬停即可查看原标题。
- **配音和字幕**使用你选择的语言，当视频为其他语言时会自动开启。
- **赞助跳过**功能由 [SponsorBlock](https://sponsor.ajay.app/) 提供支持。默认关闭，直到你手动开启。
- **YouTube 链接。** 邮件、信息和其他应用中的链接可以直接在这里打开。
- 可自定义的**右键菜单**和**键盘快捷键**。
- **备份。** 将你的设置、分组和播放队列导出到一个文件，并在另一台 Mac 上导入。
- 支持 10 种语言：英语、德语、西班牙语、法语、意大利语、葡萄牙语、日语、韩语、简体中文和繁体中文，提供浅色和深色主题。

[指南（英文）](docs/GUIDE.md)涵盖了每一次点击、快捷键和设置。

## 安装

Unfeed 运行在 macOS 13 或更高版本上，支持 Apple Silicon 和 Intel 芯片。

**使用 Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**手动安装**

从[最新发布版本](https://github.com/lavinialencar/unfeed/releases/latest)下载 zip 压缩包，解压并将 Unfeed 拖入应用程序文件夹。

**首次打开时**

macOS 会提示无法验证 Unfeed，因为该应用没有 Apple 的付费签名。点击**完成**，打开“系统设置”，然后进入“隐私与安全性”，点击**仍要打开**。在弹出的窗口中确认。你只需要做这一次。

![三个步骤：打开 Unfeed 并点击完成，在隐私与安全性中点击仍要打开，然后再次点击仍要打开进行确认](docs/first-open-en.png)

[观看安装视频](https://youtu.be/2oCdQ8iv2Ys)（1 分钟，英文）。

之后 Unfeed 会询问你想看什么内容，并允许你登录 Google 账号或在不登录的情况下使用。

如果你愿意，可以用一条命令[从源码构建](CONTRIBUTING.md#build-it)。

## 常见问题

<details>
<summary><b>它能拦截广告吗？</b></summary>

是的。[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) 内置在应用中，从一开始就处于开启状态。它需要 macOS 15.4 或更高版本。在旧版本中其他所有功能都能正常使用，但广告会照常播放。

要将其关闭，请打开设置并使用**拦截广告**开关。

YouTube 可以检测到拦截器是否开启并显示有关中断的通知，Unfeed 会将其隐藏。如果某天视频开始卡顿，请关闭该开关并检查更新，因为过滤规则会随着应用一起更新。拦截广告违反了 YouTube 的条款，并且创作者无法从你没有看到的广告中获得收入。

赞助跳过是另一回事：它会跳过创作者在视频内部录制的付费赞助片段。
</details>

<details>
<summary><b>登录我的 Google 账号安全吗？</b></summary>

你是在 Google 自己的页面上登录的，会话由 macOS 存储在你的 Mac 上。Unfeed 没有服务器可以将其发送出去。你也可以在未登录的状态下使用该应用。如果你想检查，代码全都在这里。
</details>

<details>
<summary><b>有什么数据会离开我的 Mac 吗？</b></summary>

Unfeed 没有服务器，也没有数据分析。你的分组、播放队列、隐藏频道和观看列表都保留在你的 Mac 上。除了 YouTube 和 Google 之外，该应用只与一个服务通信：

| 功能 | 请求地址 | 发送内容 | 默认状态 |
|---|---|---|---|
| 不要标题党 | sponsor.ajay.app | 视频 ID 哈希的前 4 个字符 | 开启 |
| 跳过赞助 | sponsor.ajay.app | 视频 ID 哈希的前 4 个字符 | 关闭 |

原始标题来自 YouTube，请求时不带你的账号或 Cookie。这三项功能在设置中都有独立的开关。
</details>

<details>
<summary><b>我可以下载任何视频吗？</b></summary>

请下载属于你自己的视频、拥有允许下载许可（例如知识共享协议 Creative Commons）的视频，或者创作者允许你保留的视频。YouTube 的条款不允许下载其他视频，你保存的内容需要自行承担责任。

Unfeed 会调用安装在你 Mac 上的 yt-dlp，且不会带上你的账号。私享视频、会员专享视频和年龄限制视频无法下载。如果某天下载停止工作，请使用 `brew upgrade yt-dlp` 进行更新。
</details>

<details>
<summary><b>看起来有些地方坏了。怎么办？</b></summary>

YouTube 会不定期更改其网站，并且某些账号会优先获得这些更改。[提交 Issue](https://github.com/lavinialencar/unfeed/issues/new/choose)，附上截图和你的 macOS 版本。
</details>

## 帮助完善它

我独自维护 Unfeed，因此每一个建议、错误报告和 Pull Request 都很有帮助。

| 你想 | 请这样做 |
|---|---|
| 提出建议，无论大小 | [发送想法](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml)。无需编写代码 |
| 报告损坏或缓慢的问题 | [报告 Bug](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml)，提供操作步骤和你的 macOS 版本 |
| 修改代码 | 提交 Pull Request。小的修复不需要先开 Issue |
| 添加你的语言 | 复制 [`Strings-en.swift`](Sources/Strings-en.swift) 并翻译。应用中的所有文本都在这里 |

速度报告尤其有用：请说明哪个页面很慢以及你加载了多少个标签页。[CONTRIBUTING.md](CONTRIBUTING.md) 展示了如何构建应用、代码的各个部分位于何处，以及哪里最需要帮助。

## 致谢

Unfeed 起源于 pinhoco 的 [Brisa](https://github.com/pinhoco/Brisa)（采用 MIT 许可证），并在本仓库中保留了其历史记录。赞助片段来自 [SponsorBlock](https://sponsor.ajay.app/)，社区标题来自 [DeArrow](https://dearrow.ajay.app/)，两者均采用 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) 许可证。

广告由 Raymond Hill 及其贡献者开发的 [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) 拦截。这是一个独立的程序，在未经修改的情况下根据 [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt) 包含在内，其源代码位于 [gorhill/uBlock](https://github.com/gorhill/uBlock)。

演示解说由合成语音 [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M) 完成。背景音乐是来自 Pixabay 的 DELOSound 的 [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/)。

图片和演示中的视频由 [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) 和 [NASA Goddard](https://www.youtube.com/@NASAGoddard) 提供，他们与本项目无任何关联。视频、封面、缩略图和频道图片均归其创作者所有。

Unfeed 是一款非官方应用。它不隶属于 YouTube 或 Google，也未获得其认可或赞助。YouTube 是 Google LLC 的商标。

[MIT 许可证](LICENSE)，uBlock Origin Lite 除外（如上所述）。
