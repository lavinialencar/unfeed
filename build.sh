#!/bin/zsh
# Builds Unfeed.app (Intel and Apple Silicon in one app, macOS 13 or later).
#   ./build.sh              build, install in /Applications and open
#   ./build.sh --no-open    build and install, without opening
#   ./build.sh --no-quit    install without closing a running Unfeed (the new version starts on next launch)
#   ./build.sh --package    build dist/Unfeed-<version>.zip, without installing
# Needs Apple's command line tools (xcode-select --install).
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
NAME="Unfeed"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$HERE/Resources/Info.plist")
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$HERE/Resources/Info.plist")
# optional and ignored by git: a local build that keeps the data of another bundle identifier
if [[ -f "$HERE/.bundle-id" && "$*" != *--package* ]]; then BUNDLE_ID=$(<"$HERE/.bundle-id"); fi
"$HERE/ublock.sh"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/$NAME.app"
RES="$APP/Contents/Resources"
mkdir -p "$APP/Contents/MacOS" "$RES"/{en,de,es,fr,it,pt-BR,ja,ko,zh-Hans,zh-Hant}.lproj
ditto "$HERE/.ublock" "$RES/ublock"
cp "$HERE/web/style.css" "$HERE/web/page.js" "$RES/"
cp "$HERE/Resources/Info.plist" "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set CFBundleIdentifier $BUNDLE_ID" "$APP/Contents/Info.plist"
# one folder per language: macOS uses them to translate its own texts (Window menu, About panel)
touch "$RES"/{en,de,es,fr,it,pt-BR,ja,ko,zh-Hans,zh-Hant}.lproj/InfoPlist.strings

# icon (the two smallest sizes use a version with a larger cube)
SET="$WORK/icon.iconset"; mkdir -p "$SET"
for t in 16 32 128 256 512; do
  one="$HERE/Resources/icon.png"; two="$HERE/Resources/icon.png"
  (( t <= 32 )) && one="$HERE/Resources/icon-small.png"
  (( t == 16 )) && two="$HERE/Resources/icon-small.png"
  sips -z $t $t "$one" --out "$SET/icon_${t}x${t}.png" >/dev/null
  sips -z $((t*2)) $((t*2)) "$two" --out "$SET/icon_${t}x${t}@2x.png" >/dev/null
done
iconutil -c icns "$SET" -o "$RES/icon.icns"

# compile for both processors and join them in one file
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target $arch-apple-macos13.0 \
    -framework AppKit -framework WebKit \
    "$HERE"/Sources/*.swift -o "$WORK/$NAME-$arch"
done
lipo -create "$WORK/$NAME-arm64" "$WORK/$NAME-x86_64" -output "$APP/Contents/MacOS/$NAME"
codesign --force --deep --sign - -i "$BUNDLE_ID" "$APP" 2>/dev/null

if [[ "$*" == *--package* ]]; then
  mkdir -p "$HERE/dist"
  rm -f "$HERE/dist/$NAME-$VERSION.zip"
  ditto -c -k --norsrc --noextattr --keepParent "$APP" "$HERE/dist/$NAME-$VERSION.zip"
  echo "Package: $HERE/dist/$NAME-$VERSION.zip"
  shasum -a 256 "$HERE/dist/$NAME-$VERSION.zip"
  exit 0
fi

[[ "$*" == *--no-quit* ]] || pkill -x "$NAME" 2>/dev/null || true
# replace only the contents: the folder stays the same, so the Dock icon is kept
mkdir -p "/Applications/$NAME.app"
rm -rf "/Applications/$NAME.app/Contents"
ditto "$APP" "/Applications/$NAME.app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "/Applications/$NAME.app"
[[ "$*" == *--no-open* || "$*" == *--no-quit* ]] || open "/Applications/$NAME.app"
echo "Installed: /Applications/$NAME.app"
