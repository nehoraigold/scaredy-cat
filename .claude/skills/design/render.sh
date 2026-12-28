#!/usr/bin/env bash
# Renders one artboard of a Design canvas to a PNG at 1x. macOS with Google Chrome; needs network for web fonts.
# Usage: render.sh <artboard.dc.html> <output.png> [<state as JSON>] [<width> <height>]
set -euo pipefail

readonly CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
# Headless Chrome won't lay out narrower than this, so narrow artboards are rendered wide and cropped.
readonly MIN_WINDOW_WIDTH=800

artboard=$1 output=$2 state=${3:-} width=${4:-390} height=${5:-844}
skill_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cp "$artboard" "$work/artboard.dc.html"
cp "$skill_dir/support.js" "$work/support.js"
mkdir -p "$(dirname "$output")"

hash=$(jq -rn --arg state "$state" '$state | @uri')
window_width=$(( width > MIN_WINDOW_WIDTH ? width : MIN_WINDOW_WIDTH ))
"$CHROME" --headless=new --disable-gpu --no-first-run --allow-file-access-from-files \
  --user-data-dir="$work/profile" --hide-scrollbars --force-device-scale-factor=1 \
  --window-size="$window_width,$height" --virtual-time-budget=6000 \
  --screenshot="$work/shot.png" "file://$work/artboard.dc.html#$hash" > /dev/null 2>&1
sips -c "$height" "$width" --cropOffset 0 0 "$work/shot.png" --out "$output" > /dev/null
