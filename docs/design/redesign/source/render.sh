#!/bin/sh
# Renders every mockup to <output folder> at 390x844. macOS with Google Chrome; needs network for the font.
# Usage: docs/design/redesign/source/render.sh <output folder>
set -e
mkdir -p "$1"
out=$(cd "$1" && pwd)
cd "$(dirname "$0")"
profile=$(mktemp -d)
trap 'rm -rf "$profile"' EXIT
shot() {
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --no-first-run \
    --allow-file-access-from-files --user-data-dir="$profile" --hide-scrollbars --force-device-scale-factor=1 \
    --window-size=800,844 --virtual-time-budget=6000 --screenshot="$out/$1.png" "file://$PWD/$2.dc.html#$3" >/dev/null 2>&1
  sips -c 844 390 "$out/$1.png" >/dev/null
}
shot settings_menu ASettingsMenu
shot settings_warnings ASettingsWarnings
shot settings_spoilers ASettingsSpoilers
shot settings_display_motion ASettingsDisplay
