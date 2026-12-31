# Contributing

## Report a bug

Open an issue with your macOS version, the Unfeed version (Unfeed menu, then About) and the steps that cause it. If it happens on one video, include the link. YouTube tests changes on some accounts first, so a screenshot helps a lot.

## Build it

You need Apple's command line tools (`xcode-select --install`). There is no Xcode project. The only thing the build downloads is uBlock Origin Lite, at a fixed version with its hash checked.

```bash
git clone https://github.com/lavinialencar/unfeed.git
cd unfeed
./build.sh
```

This builds the app, installs it in `/Applications` and opens it. An app built on your own Mac skips the macOS warning.

| Option | What it does |
|---|---|
| `--no-open` | Installs without opening |
| `--no-quit` | Installs without closing the Unfeed that is running |
| `--package` | Only creates the zip in `dist/` |

## Find your way around

| File | What is in it |
|---|---|
| `Sources/main.swift` | Window, toolbar and tabs |
| `Sources/Player.swift` | Player, miniplayer, queue and settings |
| `Sources/Groups.swift` | Channel groups, per-channel memory, hidden words, sponsors |
| `Sources/CalmTitles.swift` | Original and calmer titles, watched videos |
| `Sources/AdBlock.swift`, `ublock.sh` | Loading uBlock Origin Lite, and which version of it |
| `Sources/Updates.swift`, `Sources/Updater.swift` | The daily check for a new version, and the button that installs it |
| `Sources/Downloads.swift` | Downloads through yt-dlp, the download window and its list |
| `Sources/Transcript.swift` | Turning captions into text, timed text or SRT |
| `Sources/Welcome.swift` | The screens of the first open |
| `Sources/Rest.swift` | Tabs at rest, memory, and the player kept for the next video |
| `Sources/Links.swift` | YouTube links from other apps |
| `Sources/Shortcuts.swift` | Keyboard shortcuts |
| `Sources/Backup.swift` | Export and import |
| `Sources/Menus.swift`, `Sources/Guide.swift` | Right-click menus and the guide |
| `Sources/Strings-*.swift` | Every text, one file per language. `Strings.swift` decides which one to use |
| `web/style.css`, `web/page.js` | Styles and rules applied to the YouTube page |
| `Resources/` | App icon and `Info.plist` |
| `docs/` | The guide and the images |
| `Casks/unfeed.rb` | The Homebrew cask |
| `scripts/`, `.github/workflows/adblock.yml` | The Monday job that brings a newer uBlock Origin Lite |
| `scripts/check-youtube.py`, `.github/workflows/watch.yml` | The daily check that YouTube still looks the way Unfeed expects |

When YouTube changes its site and something breaks, the fix is usually in `web/`.

Changed what Unfeed hides or how it reads a page? Run `python3 scripts/check-youtube.py dist/Unfeed-X.zip`. It walks through search, a channel and a video in a separate copy of the app, signed out. GitHub runs it every day for search and channels and opens an issue when YouTube changes something. YouTube doesn't play videos on GitHub's network without an account, so the video page is only checked when you run it yourself.

uBlock Origin Lite is updated by the "Ad blocker" job every Monday. To do it by hand, run `./ublock.sh --update`, then `./build.sh --package` and `python3 scripts/check-package.py dist/Unfeed-X.zip`, which opens a separate copy of the app and checks that ads are blocked. The version and hash are in `ublock.sh`, so commit that file.

To add a language, copy `Sources/Strings-en.swift`, translate the right side and add the language in `Sources/Strings.swift`. The Portuguese text is the key for each line.

## Where help is wanted

- **Speed.** Anything that makes a page open sooner or a tab in the background cost less. Include what you measured, before and after.
- **Accounts that look different.** YouTube tests layouts on some accounts first. If a button or strip shows up for you, a screenshot and a rule in `web/` fix it for everyone.
- **Languages.** The app speaks English, German, Spanish, French, Italian, Portuguese, Japanese, Korean, and Simplified and Traditional Chinese. Corrections from native speakers are welcome.
- **Intel Macs and older macOS.** I test on Apple silicon with the current macOS.
- **Accessibility.** VoiceOver labels and keyboard paths.

## How speed works here

- A tab that is not in front rests (`Sources/Rest.swift`): it is hidden for real, so WebKit stops drawing it.
- The closed player is kept for the next video, which then opens inside it instead of loading YouTube again.
- When the Mac runs short of memory, tabs nobody opened in the last 10 minutes are let go and load again on click.
- In `web/page.js`, avoid timers and watchers over the whole page, and measure before you change the page, not after.

## Send a pull request

What helps a pull request get merged:

- One change per pull request.
- Anything that hides or changes what people see gets a switch in Settings.
- New text goes in `Sources/Strings-en.swift`, and in the other languages you speak. What is missing in a language shows up in English.
- No analytics, and no new server without a switch and a line in the README, under "What leaves my Mac?".

Not sure if something fits? Open an [idea](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml) first and we talk it over there.

## A note on the code

Identifiers are in Portuguese, because that is how the project started. Comments are in English. Either language is fine in new code.
