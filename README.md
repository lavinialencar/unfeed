<p align="center"><img src="icon.png" width="128" alt="Unfeed icon"></p>
<h1 align="center">Unfeed</h1>
<p align="center"><b>A calm, native way to watch YouTube on your Mac.</b></p>
<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest">Download</a> ·
  <a href="#install">Install</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="README.pt-BR.md">Português</a>
</p>

![A video playing in Unfeed, with the speed and skip buttons next to the time](docs/player.png)

Unfeed is a small macOS app written in Swift. It opens YouTube in a clean window, without Shorts, Playables or Hype, and adds what the site is missing: a queue that survives a restart, channel groups, and settings remembered per channel. It uses the web engine that ships with macOS, so there is no bundled browser and the download is under 3 MB.

> Unofficial app. Not affiliated with, endorsed by or sponsored by YouTube or Google. YouTube is a trademark of Google LLC.

## What it does

### A quieter page
- No Shorts, Playables, posts or Hype in Home, search and channels. A Shorts link opens as a regular video.
- Hide any video by a word in its title. Whole words only: `car` won't hide `cartoon`.
- Hide a channel with a right-click.
- Turn comments and recommendations off.

### Your channels, your way
- **Channel groups.** On the Channels page, click New group, pick the channels and give it a name. The group becomes a filter there and at the top of Subscriptions. The same page has search, sorting and an unsubscribe button on every card.
- **Remember for this channel.** Speed, captions and quality can be saved for a single channel.
- **Original titles.** YouTube translates video titles on its own. Unfeed shows what the channel wrote.
- **No clickbait.** Titles lose the all caps, emoji and "!!!". When the [DeArrow](https://dearrow.ajay.app/) community has written a better title in the same language, that one is used. Hover over a title to see the original.
- **Hide what you don't need.** Videos you have watched and members-only videos disappear from Home, Subscriptions and suggestions. Each one has its own switch in Settings.
- **Skip sponsors.** Off until you turn it on. Segments marked by the SponsorBlock community are skipped, with a Back button if you want to watch them.

### A better player

![Browsing a channel while the video keeps playing in the corner](docs/miniplayer.png)

- **Queue** you can reorder by dragging. It is still there after you quit.
- **Miniplayer** that keeps playing in the corner while you browse.
- **Picture in Picture** when you leave the app.
- Speed in steps of 0.25, plus 10 seconds back and forward, right next to the time.
- Default quality, dubbing and captions. For a video in another language, Unfeed turns on the dub you picked, or captions if there is no dub.
- **Chapters** open as a list beside the video.
- Copy the current frame, or a link to the exact moment.

### At home on the Mac

<img src="docs/settings.png" width="420" alt="Unfeed settings: hide by word, original titles, hide watched videos, quality, dubbing and captions">

- Right-click menus on videos, channels, playlists and tabs.
- YouTube links clicked in other apps can open here. Turn it on in Settings: macOS asks you to confirm, and every other link still goes to your browser. Links clicked inside a browser stay in it.
- Keyboard shortcuts you can change.
- Export settings, groups, queue and shortcuts to a file, and import them on another Mac.
- YouTube Music in its own tab.
- Light and dark themes, and the system's glass toolbar on macOS 26.
- English, Portuguese and Spanish.

## Install

You need macOS 13 or later, on Apple Silicon or Intel.

### Download

1. Get `Unfeed-1.0.0.zip` from the [latest release](https://github.com/lavinialencar/unfeed/releases/latest), unzip it and move Unfeed to Applications.
2. Open it. macOS will say it can't verify the app, because Unfeed has no paid Apple signature.
3. Go to System Settings, then Privacy & Security, and click **Open Anyway**. You only do this once.

### Build it yourself

Install Apple's command line tools with `xcode-select --install`, then:

```bash
git clone https://github.com/lavinialencar/unfeed.git
cd unfeed
./build.sh
```

It builds the app, installs it in `/Applications` and opens it. An app built on your own Mac skips the warning above.

## Clicks and shortcuts

| On the video | |
|---|---|
| 1 click | Play or pause |
| 2 clicks | Full screen |
| 1 right-click | Menu |
| 2 right-clicks | Picture in Picture |

On the miniplayer, 1 click brings the video back to full size. The other three work the same.

| Keyboard | |
|---|---|
| ⌘1 to ⌘7 | Open the tabs |
| ⌘F | Search |
| ⌘[ and ⌘] | Back and forward |
| ⌘R | Reload |
| ⌘+ ⌘− ⌘0 | Interface size |
| ⇧⌘K | Play or pause |
| ⇧⌘N, ⇧⌘L | Next in queue, open queue |
| ⇧⌘M, ⇧⌘P | Miniplayer, Picture in Picture |
| ⇧⌘W | Close the video |

To change any of them, open Settings, then Keyboard shortcuts. `unfeed://watch?v=ID` opens a video from Shortcuts or a script.

## Privacy

- There is no Unfeed server, and no analytics.
- You sign in to Google inside the app. The session stays on your Mac.
- Groups, queue, hidden channels and per-channel settings stay on your Mac.
- Skip sponsors is off by default. When on, it asks `sponsor.ajay.app` about the video you open. It sends only the first 4 characters of a hash of the video ID, never the ID itself.
- Original titles asks YouTube itself for the title of the videos on the page, without your account or cookies. You can turn it off in Settings.
- No clickbait is on by default. It asks `sponsor.ajay.app` for DeArrow titles for the videos on the page, also with only the first 4 characters of a hash. Capitals and emoji are cleaned up on your Mac. You can turn it off in Settings.
- The list of videos you have watched here stays on your Mac.

## How it is built

| File | What is in it |
|---|---|
| `Sources/main.swift` | Window, toolbar and tabs |
| `Sources/Player.swift` | Player, miniplayer, queue and settings |
| `Sources/Groups.swift` | Channel groups, per-channel memory, hidden words, sponsors |
| `Sources/CalmTitles.swift` | Original and calmer titles, watched videos |
| `Sources/Links.swift` | YouTube links from other apps |
| `Sources/Shortcuts.swift` | Keyboard shortcuts |
| `Sources/Backup.swift` | Export and import |
| `Sources/Menus.swift`, `Sources/Guide.swift` | Right-click menus and the guide |
| `Sources/Strings.swift` | Every text, in three languages |
| `web/style.css`, `web/page.js` | Styles and rules applied to the page |

YouTube changes its site from time to time. When something breaks, the fix is usually in `web/`.

To add a language, add a column in `Sources/Strings.swift`. The Portuguese text is the key for each line. Code identifiers are in Portuguese too, with comments in English.

## Credits

- Unfeed started from [Brisa](https://github.com/pinhoco/Brisa) by pinhoco (MIT), and its history is kept in this repository.
- Sponsor segments come from [SponsorBlock](https://sponsor.ajay.app/) and community titles from [DeArrow](https://dearrow.ajay.app/), both licensed under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
- The screenshots show [Big Buck Bunny](https://peach.blender.org/), © Blender Foundation, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), and the Blender channel.

## Contributing

Bug reports and pull requests are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
