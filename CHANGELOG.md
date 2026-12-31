# Changelog

## 1.8.1

- The Shorts filter above search results is hidden again. YouTube had changed how it is built
- A daily check on GitHub opens YouTube search and channels in Unfeed and tells us when something it hides comes back

## 1.8.0

Unfeed updates itself with one click, and the ad blocker works from the first open in every language.

- **Update** in the notice and in Settings downloads the new version, checks it against the hash GitHub publishes, swaps the app and opens it again. If any check fails, the app stays as it was and the release page opens
- Fixed: on a Mac in any language but English, a new install could leave video ads playing. uBlock turned on an extra list for that language, macOS never answered one of its requests, and it stopped before finishing. If you had this problem, updating fixes it
- A page opened before the ad blocker is ready for the first time loads again by itself
- uBlock Origin Lite 2026.1228.1533
- Every Monday, a job on GitHub looks for a newer uBlock Origin Lite. It builds the app, checks that ads are still blocked, and only then publishes a version

## 1.7.0

Unfeed now speaks 10 languages. New ones: German, French, Italian, Japanese, Korean, and Simplified and Traditional Chinese.

- Every text of the app is translated, from the menus to the guide. It follows your Mac, or choose it in Settings, Language
- Captions and dubbing can be in Simplified or Traditional Chinese
- Hiding videos by word works in languages written without spaces between words
- The Shorts tab on channels is also hidden with YouTube in Japanese

## 1.6.3

Six fixes from reading the last part of the code that had not been reviewed:

- With captions set to off, turning them on for one video brought Portuguese captions, even with the app in English or Spanish
- A channel hidden right after opening its menu could keep showing part of its videos
- The same channel could appear twice among the recently visited
- "Back" on the skipped sponsor notice, clicked after changing videos, moved the new video
- Signing out reloads the other tabs even when the account photo had never loaded
- Two switches in Settings could end up reversed when the same option was changed from a menu

## 1.6.2

Six fixes from another review of the code:

- Turning the ad blocker off while it was still loading left it running with the switch off
- Clicking the Music tab again goes to its home without stopping the song
- Changing the preload setting no longer closes the Music tab while something is playing
- youtu.be links in descriptions open inside Unfeed, no longer in your browser
- Google links clicked on a video page open in your browser, no longer on top of the video
- Switching accounts quickly could leave the previous account's photo in the corner

## 1.6.1

Scrolling a video page is smoother while the comments load. Some of Unfeed's own style rules made every new comment cost about a third more to draw. The hitch in that moment fell from 0.47 to 0.26 seconds in our test, about the same as plain YouTube on the same engine. Nothing changes in how the pages look.

## 1.6.0

- **New version notice.** Unfeed asks GitHub once a day and shows a Download button when there is something newer. It never installs by itself, and Settings has a switch
- **A screen for when the internet drops.** Pages could stay blank or show YouTube's own error, which only came back by hand. Now the page returns when the connection does
- **Report a problem**, in Settings, opens the form on GitHub with your app and macOS versions filled in
- Queue and download thumbnails no longer pile up in memory ([#1](https://github.com/lavinialencar/unfeed/issues/1))

## 1.5.4

Small animations where the app used to change without a sign:

- The queue button bounces whenever the queue grows, also when you add several videos at once
- Videos fade in when you open a channel group
- The mark on a selected video or channel pops when you click, and the selection bar slides in and out
- The chapter list slides in beside the video

All of them last a quarter of a second or so, and none run if Reduce motion is on in macOS.

## 1.5.3

The app is much lighter when it opens. The ad blocker was rebuilding its 120,000 rules at every launch: 23 seconds of processor in our test, now 2. It blocks the same requests as before.

Playing videos:

- A preview ending in the side column no longer skips the main video to the next in the queue
- Opening the large page while the video floats no longer leaves a black page or an invisible small player
- Starting a song pauses the video
- Going back to automatic quality works after picking a fixed one
- If macOS closes the video page to free memory, it comes back at the same second

Tabs, menus and settings:

- The Channels tab works in full when it is the first page to load in its tab
- Playlists have Play again in the right-click menu
- A YouTube Music link from another app opens that song even when Music is already open
- Account pages opened from the Music tab no longer take its place
- Importing settings replaces everything it promises to; what was missing from the file used to stay
- Signing out refreshes the other tabs, which still showed the account that left

Under the hood:

- Cancelling a download cleans up its unfinished pieces, and a cancelled cover or transcript is no longer saved
- Hidden tabs are released from memory, and nothing reloads while the window is closed
- Turning the blocker on or off, or changing the language, reloads the tabs one by one
- Ads and other sites embedded in a page can no longer send commands to the app

## 1.5.2

A round of bug fixes. Playing videos:

- Closing a video right after opening it could leave its sound playing with nothing on screen
- Back returns to the list you came from, instead of an older video
- After reopening the app, a video picked beside the resumed one now plays, with sound
- The next video in the queue no longer leaves fullscreen or takes the keyboard while you type a search
- Turning Picture in Picture off with the button returns the video to the corner, instead of opening the full page
- Links with a time (`?t=120`) start at that time, even when the video is already open
- A song in YouTube Music pauses when a video opens
- Links in a description open in your browser without shrinking the video

On screen:

- Live chat sits beside the video, no longer on top of it
- Playlists show up beside the video even with recommendations turned off
- The small player can no longer get stuck under the toolbar
- Playlists and Mixes keep their own name, and are no longer hidden or queued as if they were their first video
- Thumbnail buttons go away when the mouse leaves

Under the hood:

- The Channels page used the processor nonstop while open
- The list you left scrolled down no longer reloads while you watch a long video
- Quality, dubbing and subtitle choices made with no video open apply to the next one
- ⌘W closes the window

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
