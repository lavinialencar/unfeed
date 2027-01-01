<h1><img src="docs/hero.png" alt="Unfeed. YouTube, minus the noise. A native Mac app with an ad blocker built in. Free and open source."></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-en-dark.png"><img src="docs/buttons/download-en.png" height="40" alt="Download for Mac"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-en-dark.png"><img src="docs/buttons/website-en.png" height="40" alt="Website"></picture></a>&nbsp;
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-en-dark.png"><img src="docs/buttons/install-en.png" height="40" alt="Install"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-en-dark.png"><img src="docs/buttons/guide-en.png" height="40" alt="Guide"></picture></a>&nbsp;
  <a href="#questions"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-en-dark.png"><img src="docs/buttons/questions-en.png" height="40" alt="Questions"></picture></a>
</p>

<p align="center">
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeed opens YouTube in its own Mac window, **with an ad blocker built in**, and leaves out most of what YouTube puts between you and a video. Your subscriptions, playlists and history are all there, because it is your own YouTube account.

It is written in Swift and uses the web engine that already comes with macOS. The download is about 11 MB, and most of that is the ad blocker.

[![Watch the demo, 103 seconds with sound. Same video, less YouTube: a crowded YouTube page beside the same video in Unfeed](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[Watch the demo](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7), 103 seconds. It starts on the YouTube home page and ends in Unfeed. More on the [website](https://lavinialencar.com.br/en/lab/unfeed/).

## A queue that stays

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="The queue opens over a video, a video is dragged to the top, the app quits, and the queue is still there on Thursday"></picture>

Click the queue button on any thumbnail and the video goes to the end of the line. Drag to reorder, click the X to remove. When one video ends, the next one starts.

The queue is saved when you quit, so it is still there the next time you open the app.

## Ad blocker built in

![Ad blocker built in. The Block ads switch from the app's settings, turned on](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) comes inside the app and is on the first time you open it, with no extension to install. It blocks video ads and the sponsored cards in search and next to the video. One switch in Settings turns it off.

It needs macOS 15.4 or later. [What to know about blocking ads on YouTube](#questions).

## Select a whole page

![Four videos selected on a channel page, with a bar to queue or download them](docs/select.png)

On any channel, on Subscriptions, Home or search, click the circle on a thumbnail and keep clicking. Then send everything to the queue, or download it, in one go.

## Downloads

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="The 3-dot menu opens, Download video is clicked, and the window switches between video, audio and transcript"></picture>

Open the 3-dot menu of a video, on its thumbnail or under the player, and pick **Download video**. Choose the quality, the file format (MP4, MOV, MKV or WebM) and the folder. For audio only, there is M4A, MP3, WAV and Opus. A download list shows the progress and finds the file for you. The same menu saves the thumbnail and the transcript, as plain text, text with times or SRT subtitles.

Downloads use [yt-dlp](https://github.com/yt-dlp/yt-dlp) and [ffmpeg](https://ffmpeg.org), two free programs that don't come with Unfeed. If they are missing, it offers to install them. [What you can download](#questions).

## Your channels, in groups

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="Channels are added to a group called Space, the group is created, and Subscriptions shows only its videos"></picture>

Start from Subscriptions or from the Channels page. Pick the channels, name the group, and it becomes a filter at the top of Subscriptions. Click Space and you only see videos from your space channels. The Channels page also lets you search, sort and unsubscribe.

## YouTube Music in the same window

![YouTube Music open in its own tab inside Unfeed](docs/music.png)

Music has its own tab, next to your subscriptions, so you don't need a second app or a browser tab for it.

## Only the videos

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="The Comments and Recommendations switches are turned off one by one, and each part leaves the video page"></picture>

**Gone from the start**

- Ads
- Shorts
- Playables, posts, polls and the other strips YouTube puts in the middle of Home
- The "Most relevant" shelf in Subscriptions, so you get your channels by date
- Join, Hype and Thanks buttons

**You decide, with a switch for each**

- Comments
- Suggested videos beside the player
- Videos you have watched, and members-only videos
- Any video with a word you choose in the title

## Keep watching while you browse

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="A video is playing, the page goes back to Kurzgesagt's channel, and the video keeps playing in the bottom corner"></picture>

Open another page and the video moves to the corner. Cover the window with another app and it floats on top.

## And also

- **Settings per channel.** Watch one channel at 1.5x and another with captions. Unfeed remembers.
- **Calmer titles.** No automatic translation, no all caps, no emoji. Hover to see the original.
- **Dubbing and captions** in the language you pick, turned on by themselves when a video is in another language.
- **Sponsor skipping** with [SponsorBlock](https://sponsor.ajay.app/). Off until you turn it on.
- **YouTube links** from Mail, Messages and other apps can open here.
- **Right-click menus** and **keyboard shortcuts** you can change.
- **Backup.** Export your settings, groups and queue to a file, and import them on another Mac.
- In 10 languages: English, German, Spanish, French, Italian, Portuguese, Japanese, Korean, and Simplified and Traditional Chinese. With light and dark themes.

The [guide](docs/GUIDE.md) covers every click, shortcut and setting.

## Install

Unfeed runs on macOS 13 or later, on Apple Silicon and Intel.

**With Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**By hand**

Download the zip from the [latest release](https://github.com/lavinialencar/unfeed/releases/latest), unzip it and move Unfeed to Applications.

**The first time you open it**

macOS will say it can't verify Unfeed, because the app doesn't have Apple's paid signature. Click **Done**, open System Settings, then Privacy & Security, and click **Open Anyway**. Confirm in the window that comes up. You only do this once.

![Three steps: open Unfeed and click Done, click Open Anyway in Privacy & Security, then click Open Anyway again to confirm](docs/first-open-en.png)

[Watch the install](https://youtu.be/2oCdQ8iv2Ys) in a 1-minute video.

Then Unfeed asks what you want to see, and lets you sign in with Google or use it without an account.

If you prefer, [build it from source](CONTRIBUTING.md#build-it) with one command.

## Questions

<details>
<summary><b>Does it block ads?</b></summary>

Yes. [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) comes inside the app and is on from the start. It needs macOS 15.4 or later. On older versions everything else works, but ads play.

To turn it off, open Settings and use the **Block ads** switch.

YouTube can tell when a blocker is on and shows a notice about interruptions, which Unfeed hides. If videos start to stall one day, turn the switch off and check for an update. The filters come with the app, and a new version comes out every Monday if uBlock has newer ones. Blocking ads goes against YouTube's terms, and creators don't earn from ads you never see.

Sponsor skipping is a different thing: it jumps over the paid segments that creators record inside their videos.
</details>

<details>
<summary><b>Is it safe to sign in to my Google account?</b></summary>

You sign in on Google's own page, and the session is stored on your Mac by macOS. Unfeed has no server to send it to. You can also use the app signed out. The code is all here if you want to check.
</details>

<details>
<summary><b>What leaves my Mac?</b></summary>

Unfeed has no server and no analytics. Your groups, queue, hidden channels and watched list stay on your Mac. Besides YouTube and Google, the app talks to one service:

| Feature | Asks | Sends | Default |
|---|---|---|---|
| No clickbait titles | sponsor.ajay.app | First 4 characters of a hash of the video ID | On |
| Skip sponsors | sponsor.ajay.app | First 4 characters of a hash of the video ID | Off |

Original titles come from YouTube, asked without your account or cookies. Each of the three has a switch in Settings.
</details>

<details>
<summary><b>Can I download any video?</b></summary>

Download what is yours, what has a license that allows it, such as Creative Commons, or what the creator let you keep. YouTube's terms don't allow downloading other videos, and the responsibility for what you save is yours.

Unfeed calls the yt-dlp installed on your Mac, without your account. Private, members-only and age-restricted videos don't download. If downloads stop working one day, update it with `brew upgrade yt-dlp`.
</details>

<details>
<summary><b>Something looks broken. What now?</b></summary>

YouTube changes its site from time to time, and some accounts get the change first. [Open an issue](https://github.com/lavinialencar/unfeed/issues/new/choose) with a screenshot and your macOS version.
</details>

## Help make it better

I look after Unfeed on my own, so every suggestion, bug report and pull request helps.

| You want to | Do this |
|---|---|
| Suggest something, big or small | [Send an idea](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml). No code needed |
| Report something broken or slow | [Report a bug](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) with the steps and your macOS version |
| Change the code | Open a pull request. A small fix needs no issue first |
| Add your language | Copy [`Strings-en.swift`](Sources/Strings-en.swift) and translate it. Every text of the app lives there |

Speed reports are especially useful: say which page was slow and how many tabs you had loaded. [CONTRIBUTING.md](CONTRIBUTING.md) shows how to build the app, where each part of the code lives and where help is wanted most.

## Credits

Unfeed started from [Brisa](https://github.com/pinhoco/Brisa) by pinhoco, under the MIT license, and keeps its history in this repository. Sponsor segments come from [SponsorBlock](https://sponsor.ajay.app/) and community titles from [DeArrow](https://dearrow.ajay.app/), both [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Ads are blocked by [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home), by Raymond Hill and contributors. It is a separate program, included unmodified under [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt), and its source code is at [gorhill/uBlock](https://github.com/gorhill/uBlock).

The demo is narrated by a synthetic voice, [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). The music is [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/) by DELOSound, from Pixabay.

The videos in the images and in the demo are by [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) and [NASA Goddard](https://www.youtube.com/@NASAGoddard), who have no connection with this project. Videos, thumbnails, covers and channel pictures belong to their creators.

Unfeed is an unofficial app. It is not affiliated with, endorsed by or sponsored by YouTube or Google. YouTube is a trademark of Google LLC.

[MIT license](LICENSE), except for uBlock Origin Lite, as described above.
