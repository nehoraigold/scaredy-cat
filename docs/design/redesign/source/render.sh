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
shot movies Main
shot movies_search Main '%7B%22searching%22%3Atrue%2C%22query%22%3A%22the%22%7D'
shot movies_no_results Main '%7B%22searching%22%3Atrue%2C%22query%22%3A%22zzz%22%7D'
shot movie AMovie
shot switch_movie_sheet AMovie '%7B%22asking%22%3Atrue%7D'
shot ready AReady
shot timer_start AStart
shot timer_playing ATimer
shot timer_imminent AImminent
shot settings ASettings
shot about AAbout
shot settings_menu ASettingsMenu
shot settings_menu_about_tab ASettingsMenu '%7B%22aboutTab%22%3Atrue%7D'
shot settings_warnings ASettingsWarnings
shot settings_spoilers ASettingsSpoilers
shot settings_display_motion ASettingsDisplay
shot settings_about ASettingsAbout
shot warning_test AWarningTest
shot warning_test_waiting AWarningTestWaiting
shot warning_test_question AWarningTestQuestion
shot warning_test_felt AWarningTestFelt
shot warning_test_not_felt AWarningTestNotFelt
shot warning_test_not_felt_watch AWarningTestNotFelt '%7B%22focus%22%3Afalse%2C%22watch%22%3Atrue%7D'
shot ready_first_time AReadyFirst
shot ready_offer_test AReadyOffer
shot ready_later AReadyLater
