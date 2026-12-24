# Contributing

## Report a bug

Open an issue with your macOS version, the Unfeed version (Unfeed menu, then About) and the steps that cause it. If it happens on one video, include the link. YouTube tests changes on some accounts first, so a screenshot helps a lot.

## Change the code

1. Install Apple's command line tools: `xcode-select --install`.
2. Edit the files in `Sources/` and `web/`. There are no dependencies and no Xcode project.
3. Run `./build.sh` to build, install and open the app.

What helps a pull request get merged:

- One change per pull request.
- Anything that hides or changes what people see gets a switch in Settings.
- New text goes in `Sources/Strings.swift`, in English, Portuguese and Spanish.
- No analytics, and no new server without a switch and a line in the Privacy section of the README.

Out of scope: downloading videos and blocking ads.

## A note on the code

Identifiers are in Portuguese, because that is how the project started. Comments are in English. Either language is fine in new code.
