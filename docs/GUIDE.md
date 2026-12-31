# Unfeed guide

[Português](GUIDE.pt-BR.md)

Every click, shortcut and setting. A shorter version lives inside the app: open Settings, then the guide.

[Queue](#queue) &nbsp; [Selecting several](#selecting-several) &nbsp; [Downloads](#downloads) &nbsp; [Channels](#channels) &nbsp; [On the video](#on-the-video) &nbsp; [Right-click](#right-click) &nbsp; [What gets hidden](#what-gets-hidden) &nbsp; [Languages](#languages) &nbsp; [Keyboard](#keyboard) &nbsp; [Links from other apps](#links-from-other-apps) &nbsp; [Backup](#backup) &nbsp; [Updates and problems](#updates-and-problems)

## Queue

Hover over a thumbnail and click the queue button, or right-click a video. The queue button in the toolbar opens the list:

- drag to change the order
- click the X to remove a video
- click a thumbnail to play it

The queue is saved when you quit.

## Selecting several

Hover over a thumbnail and click the circle in its corner, or right-click a video and pick **Select videos**. From then on, a click on any video selects it instead of opening it.

- hold ⇧ and click to select everything in between
- **Add to queue** and **Download** follow the order you clicked
- **Select all** takes every video loaded on the page. Scroll down first to load more
- Esc or **Cancel** leaves

## Downloads

The 3-dot menu and the right-click menu of a video have **Download video**, **Download transcript** and **Download thumbnail**. The 3 dots under the player have them too.

| In the window | What it does |
|---|---|
| Type | Video, audio only, or the transcript |
| Quality | For one video, only the qualities it has, with the size of each. |
| Format | MP4 for video and M4A for audio, unless you pick another. Unfeed remembers it |
| Language | For a transcript: the one spoken in the video, or another one it has |
| Folder | Your Downloads folder until you choose another. Unfeed remembers it, and thumbnails go there too |

| Format | Good for |
|---|---|
| MP4 | Any device, up to 1080p. Above that, open it in IINA or VLC |
| MOV | Editing in Final Cut and iMovie. Up to 1080p |
| MKV | The best picture YouTube has. Opens in IINA and VLC |
| WebM | Usually a smaller file. Opens in browsers and VLC |
| M4A | The audio as YouTube has it |
| MP3 | Audio that opens anywhere |
| WAV | Editing audio. Takes a lot of space |
| Opus | A small file with good sound. Opens in IINA and VLC |
| TXT | Reading the transcript, or pasting it somewhere. With or without times |
| SRT | Subtitles for a video editor or player |

The download button appears in the toolbar while there is something in the list. From the list you can cancel, try again or show the file in Finder. One video downloads at a time, and what was left when you quit continues next time.

## Channels

**Groups.** In Subscriptions or on the Channels page, click **New group**, click the channels you want and type a name. The group shows up as a filter in both places. In Subscriptions, click it to see only the videos from those channels, and **Edit group** to change it. The + on a channel card adds it to a group later.

**Remember for this channel.** Right-click the video to save the current speed, captions or quality for that channel only.

**Hide a channel.** Right-click it. To bring it back, right-click the Home icon.

## On the video

| Click | Large video | Miniplayer |
|---|---|---|
| 1 click | Play or pause | Back to full size |
| 2 clicks | Full screen | Full screen |
| 1 right-click | Menu | Menu |
| 2 right-clicks | Picture in Picture | Picture in Picture |

![The player controls in Unfeed](controls.png)

1. Previous and next video. Next takes the first one in your queue. With an empty queue, it follows the YouTube playlist you are in, or plays what YouTube suggests.
2. Back and forward 10 seconds.
3. Speed, in steps of 0.25. Click the number to go back to 1x.
4. Previous and next chapter. These two show up when the video has chapters.
5. The chapter name. Click it to open the list beside the video.

The right-click menu can also loop the video, copy the current frame, or copy a link to that moment.

When another window covers Unfeed completely, or you switch to another Space, the playing video goes into Picture in Picture. A small window in front, like Finder, changes nothing. You can turn this off in Settings.

## Right-click

| On | You can |
|---|---|
| A video | Play next, play in the corner, add to the queue, download, select, save, copy the link |
| A channel | See its newest videos, add it to a group, pin it, hide it |
| A playlist | Play it, or add all of it to the queue |
| A toolbar icon | Open shortcuts for that tab, such as pinned channels and recent playlists |

## What gets hidden

Shorts, Playables, posts, polls, Hype, the "View products" tag and the "Most relevant" shelf in Subscriptions are hidden from the start. A Shorts link opens as a regular video. These have a switch in Settings:

| Setting | What it does |
|---|---|
| Block ads | Blocks ads with uBlock Origin Lite, on from the start. Needs macOS 15.4 or later. Changing it reloads your pages, and the video goes back to the same second. While it is on, YouTube's notice about interruptions is hidden |
| Show Shorts | Brings Shorts back, opened as regular videos |
| Hide by word | Hides videos with those words in the title. Whole words only: `car` won't hide `cartoon` |
| Original title | Shows the title the channel wrote, without automatic translation |
| No clickbait titles | Removes all caps, emoji and "!!!", and uses the [DeArrow](https://dearrow.ajay.app/) community title when there is one in the same language |
| Hide watched videos | Hides videos you have seen at least 90% of. History and playlists stay complete |
| Hide members-only videos | Hides them from Home, Subscriptions and suggestions |
| Skip sponsors | Skips segments marked by [SponsorBlock](https://sponsor.ajay.app/), with a Back button if you want to watch |

Comments and recommendations can be turned off too.

## Languages

Pick a language for dubbing and one for captions in Settings. When a video is in another language, Unfeed turns on the dub. If there is no dub, it turns on captions.

The app itself is in English, German, Spanish, French, Italian, Portuguese, Japanese, Korean, and Simplified and Traditional Chinese, and follows your Mac unless you choose one.

## Keyboard

| Shortcut | Action |
|---|---|
| ⌘1 to ⌘7 | Open the tabs |
| ⌘F | Search |
| ⌘[ and ⌘] | Back and forward |
| ⌘R | Reload |
| ⌘+, ⌘−, ⌘0 | Interface size |
| ⌃⌘F | Window in full screen |
| ⇧⌘K | Play or pause |
| ⇧⌘N | Next video |
| ⇧⌘B | Previous video |
| ⌥⌘→ | Next chapter |
| ⌥⌘← | Previous chapter |
| ⇧⌘L | Open the queue |
| ⇧⌘M | Miniplayer |
| ⇧⌘P | Picture in Picture |
| ⇧⌘W | Close the video |

To change any of them, open Settings, then Keyboard shortcuts.

## Links from other apps

Turn this on in Settings and YouTube links you click in other apps open in Unfeed. macOS asks you to confirm, because it works by making Unfeed the default browser. Every other link goes straight to the browser you used before. Links you click inside a browser stay in it.

From Shortcuts or a script, `unfeed://watch?v=VIDEO_ID` opens a video.

## Backup

Settings can export your preferences, groups, queue and shortcuts to a file, and import that file on another Mac. Your Google session is not included.

## Updates and problems

Once a day, Unfeed asks GitHub which version is the latest. If yours is older, a short notice shows an Update button, and Settings keeps it at the top. Clicking it downloads the new version from GitHub, checks it against the hash published there, and swaps the app, which closes and opens again. If a check fails, your version stays as it was and the release page opens. Nothing installs without your click, and a switch in Settings turns the daily check off.

The filters of the ad blocker come with the app. Every Monday, a new version comes out if uBlock Origin Lite has a newer one.

With no internet, a screen says so and the page comes back when the connection does. Try again checks right away.

Report a problem, in Settings, opens the form on GitHub with your app and macOS versions filled in. You need a GitHub account, and you can read everything before sending.
