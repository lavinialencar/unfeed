#!/bin/zsh
# Downloads the official uBlock Origin Lite for Safari into .ublock (ignored by git). build.sh copies it into the app.
#   ./ublock.sh            gets the version pinned below and checks its hash
#   ./ublock.sh --update [version]   pins the latest release, or the one given
set -e
VERSION="2026.1228.1533"
SHA256="12d656e88777a71b850a0ba3b06ea8f41be9f21d8a071ee8869a2cd1b3162a9b"
REPO="uBlockOrigin/uBOL-home"
cd "$(dirname "$0")"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

if [[ "$1" == --update ]]; then
  what="latest"; [[ -n "$2" ]] && what="tags/$2"
  auth=(); [[ -n "$GH_TOKEN" ]] && auth=(-H "Authorization: Bearer $GH_TOKEN")
  curl -fsSL "${auth[@]}" "https://api.github.com/repos/$REPO/releases/$what" -o "$WORK/latest.json"
  new=$(plutil -extract tag_name raw -o - "$WORK/latest.json")
  [[ "$new" =~ '^[0-9.]+$' ]] || { echo "Unexpected version: $new"; exit 1; }
  if [[ "$new" != "$VERSION" ]]; then
    curl -fsSL "https://github.com/$REPO/releases/download/$new/uBOLite_$new.safari.zip" -o "$WORK/new.zip"
    hash=$(shasum -a 256 "$WORK/new.zip" | cut -d' ' -f1)
    grep -q "sha256:$hash" "$WORK/latest.json" || { echo "The hash does not match the one GitHub shows"; exit 1; }
    sed -i '' -e "s/^VERSION=.*/VERSION=\"$new\"/" -e "s/^SHA256=.*/SHA256=\"$hash\"/" ublock.sh
    VERSION="$new"; SHA256="$hash"
  fi
fi

[[ -f .ublock/.version && "$(<.ublock/.version)" == "$VERSION" ]] && { echo "uBlock Origin Lite $VERSION"; exit 0; }
curl -fsSL "https://github.com/$REPO/releases/download/$VERSION/uBOLite_$VERSION.safari.zip" -o "$WORK/u.zip"
[[ "$(shasum -a 256 "$WORK/u.zip" | cut -d' ' -f1)" == "$SHA256" ]] || { echo "uBlock Origin Lite: wrong hash"; exit 1; }
mkdir "$WORK/x"; ditto -x -k "$WORK/u.zip" "$WORK/x"
[[ -f "$WORK/x/manifest.json" ]] || { echo "uBlock Origin Lite: unexpected package"; exit 1; }
echo "$VERSION" > "$WORK/x/.version"
[[ -d .ublock ]] && mv .ublock "$WORK/old"
mv "$WORK/x" .ublock
echo "uBlock Origin Lite $VERSION"
