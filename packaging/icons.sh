#!/usr/bin/env bash
# Regenerate every derived app icon from the two committed sources in assets/app-icon (512-unit
# full-bleed tiles, rx=110):
#   add-light.svg        the ADD brand mark with this app's label (LIGHT) under the gold bar; used
#                       for every size from 32 px up and as the scalable Linux icon
#   add-light-small.svg  the plain ADD mark without a label, for 16-24 px, where a label is
#                       unreadable
# The add-light-nightly.* variants are the same files with the tile fill #0504AA changed to
# #02015C. assets/app-icon/README.md says how the label was drawn.
#
# Needs: resvg (brew install resvg / cargo install resvg). On macOS, iconutil also writes the
# .icns. The outputs are committed, so builds and packaging never need these tools.
#
#   packaging/icons.sh
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="$ROOT/assets/app-icon"
SVG="$DIR/add-light.svg"
SMALL="$DIR/add-light-small.svg"
APP_ID="com.addindividualsolutions.add-light"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

command -v resvg >/dev/null || { echo "error: resvg not found (brew install resvg)" >&2; exit 1; }

# macOS icons follow Apple's grid: the tile body is 824 of 1024 px with a transparent margin, so
# the Dock shows it at the same size as other apps. 512 * 1024 / 824 = 636.27 units, margin 62.14.
mac() { sed 's/viewBox="0 0 512 512"/viewBox="-62.14 -62.14 636.27 636.27"/' "$1" >"$2"
  grep -q 'viewBox="-62.14' "$2" || { echo "error: unexpected viewBox in $1" >&2; exit 1; }; }
nightly() { sed 's/fill="#0504AA"/fill="#02015C"/' "$1" >"$2"
  grep -q '#02015C' "$2" || { echo "error: no #0504AA tile in $1" >&2; exit 1; }; }
MAC="$TMP/mac.svg"; MAC_SMALL="$TMP/mac-small.svg"; mac "$SVG" "$MAC"; mac "$SMALL" "$MAC_SMALL"
N="$TMP/n.svg"; N_SMALL="$TMP/n-small.svg"; nightly "$SVG" "$N"; nightly "$SMALL" "$N_SMALL"
N_MAC="$TMP/n-mac.svg"; N_MAC_SMALL="$TMP/n-mac-small.svg"; mac "$N" "$N_MAC"; mac "$N_SMALL" "$N_MAC_SMALL"

render() { local input="$1" size="$2" output="$3"; resvg -w "$size" -h "$size" "$input" "$output" </dev/null; }
# The labelled source from 32 px up, the plain mark below.
pick() { if [ "$2" -le 24 ]; then echo "$3"; else echo "$1"; fi; }

render "$SVG" 1024 "$DIR/add-light-1024.png"
# Runtime window/Dock icon on macOS (apps/add-light/src/main.rs embeds it).
render "$MAC" 512 "$DIR/add-light-macos-512.png"
render "$N" 1024 "$DIR/add-light-nightly-1024.png"
render "$N_MAC" 512 "$DIR/add-light-nightly-macos-512.png"
render "$N" 256 "$DIR/add-light-nightly.png"

# Linux hicolor theme. Windows and Linux use the full-bleed tile.
for s in 16 24 32 48 64 128 256 512; do
  mkdir -p "$DIR/hicolor/${s}x${s}/apps"
  render "$(pick "$SVG" "$s" "$SMALL")" "$s" "$DIR/hicolor/${s}x${s}/apps/$APP_ID.png"
done
mkdir -p "$DIR/hicolor/scalable/apps"
cp "$SVG" "$DIR/hicolor/scalable/apps/$APP_ID.svg"


# Windows .ico (and the Nightly one).
ICO_PNGS=(); N_ICO_PNGS=()
for s in 16 20 24 32 40 48 64 128 256; do
  render "$(pick "$SVG" "$s" "$SMALL")" "$s" "$TMP/ico-$s.png"
  render "$(pick "$N" "$s" "$N_SMALL")" "$s" "$TMP/n-ico-$s.png"
  ICO_PNGS+=("$TMP/ico-$s.png"); N_ICO_PNGS+=("$TMP/n-ico-$s.png")
done
(cd "$ROOT" && cargo run -q -p xtask -- ico "$DIR/add-light.ico" "${ICO_PNGS[@]}")
(cd "$ROOT" && cargo run -q -p xtask -- ico "$DIR/add-light-nightly.ico" "${N_ICO_PNGS[@]}")

# macOS .icns.
if command -v iconutil >/dev/null; then
  for v in "" "-nightly"; do
    if [ -z "$v" ]; then BIG="$MAC"; LITTLE="$MAC_SMALL"; else BIG="$N_MAC"; LITTLE="$N_MAC_SMALL"; fi
    SET="$TMP/add-light$v.iconset"
    mkdir -p "$SET"
    for s in 16 32 128 256 512; do
      render "$(pick "$BIG" "$s" "$LITTLE")" "$s" "$SET/icon_${s}x${s}.png"
      render "$(pick "$BIG" $((s * 2)) "$LITTLE")" $((s * 2)) "$SET/icon_${s}x${s}@2x.png"
    done
    iconutil -c icns -o "$DIR/add-light$v.icns" "$SET"
  done
else
  echo "warning: iconutil not found (macOS only); .icns files not regenerated" >&2
fi
echo "icons written to $DIR"
