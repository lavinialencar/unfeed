# Changelog

## 1.5.1

- Fixed two small players on screen: YouTube's own "Continue watching" player no longer shows up next to Unfeed's

## 1.5.0

- Welcome screens on the first open: choose what you want to see, then sign in with Google or use it without an account. They are also in Settings
- Choose the file format of a download: MP4, MOV, MKV or WebM for video, and M4A, MP3, WAV or Opus for audio
- Download the transcript of a video as plain text, text with times or SRT subtitles, in the languages the video has
- The download window has the same design as Settings
- Download video, transcript and thumbnail are also in the 3 dots under the player
- Picture in Picture only starts by itself when another window covers Unfeed completely, not every time you click on another app
- The player is always in theater mode, so its button is gone
- The Ask button is hidden, also when YouTube shows it as an icon
- More room between the speed and the chapter buttons
- Fixed: downloading a video again in another format could delete the first file

## 1.4.1

- The cube in the app icon is larger

## 1.4.0

- Download a video, or only its audio: choose the quality and the folder, and follow it in a download list (uses yt-dlp and ffmpeg, which Unfeed offers to install)
- Download the thumbnail of a video
- Select several videos on Home, Subscriptions, channels and search, and queue or download them together
- Both are in the 3-dot menu and in the right-click menu
- Videos start sooner: the player no longer stops and reloads to reach your chosen quality, and it is reused after you close it
- Tabs out of view stop drawing, and unused ones are let go when the Mac runs short of memory
- Fixed: word, watched and members-only filters did not apply inside a channel group

## 1.3.0

- Previous and next video buttons beside play. Next follows your queue, or YouTube's suggestion when the queue is empty
- Previous and next chapter buttons, shown when the video has chapters
- A keyboard shortcut for each of the four, which you can change

## 1.2.0

- Subscriptions always shows your channel groups, with a New group button even before you have one
- Create and edit a group from Subscriptions, and go back to its videos after saving
- Right-click a group in Subscriptions for its menu

## 1.1.1

- With the blocker on, also hides sponsored cards in search, on Home and beside the video

## 1.1.0

- Blocks ads with uBlock Origin Lite, on from the start, with a switch in Settings (macOS 15.4 or later)
- Hides the "View products" tag over videos
- New images

## 1.0.1

- New icon
- Homebrew install
- New README, images and a full guide

## 1.0.0

First release as Unfeed, built on Brisa 1.2.1.

- One player with a miniplayer, Picture in Picture and a queue that survives a restart
- Channel groups and a Channels page with search, sorting and unsubscribe
- Speed, captions and quality remembered per channel
- Original titles, calmer titles, and hiding by word, watched and members-only
- Sponsor skipping with SponsorBlock, off by default
- Chapter list beside the video
- Right-click menus and keyboard shortcuts you can change
- YouTube links from other apps, and export and import of settings
