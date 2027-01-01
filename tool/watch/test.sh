#!/usr/bin/env bash
# Throwaway for #519: proves the runner can create and boot a 45 mm and a 40 mm watch.
# The real script arrives with #462. Works in macOS's bash 3.2.
set -euo pipefail

readonly OUT='build/watch'
readonly WATCHES=('Apple Watch Series 9 (45mm)' 'Apple Watch SE 3 (40mm)')

runtime_id() {
  local sdk
  sdk="$(xcrun --sdk watchos --show-sdk-version)"
  xcrun simctl list runtimes --json | jq -r --arg v "$sdk" \
    '.runtimes[] | select(.platform == "watchOS" and .version == $v and .isAvailable) | .identifier' | head -1
}

device_type_id() {
  xcrun simctl list devicetypes --json | jq -r --arg n "$1" '.devicetypes[] | select(.name == $n) | .identifier'
}

main() {
  local runtime name type udid shot
  mkdir -p "$OUT/screenshots"
  runtime="$(runtime_id)"
  [[ -n "$runtime" ]] || { echo "No watchOS runtime matches the SDK" >&2; exit 1; }
  echo "Runtime: $runtime"
  for name in "${WATCHES[@]}"; do
    type="$(device_type_id "$name")"
    [[ -n "$type" ]] || { echo "No device type named $name" >&2; exit 1; }
    udid="$(xcrun simctl create "throwaway-519 $name" "$type" "$runtime")"
    echo "Created $name ($type): $udid"
    xcrun simctl boot "$udid"
    xcrun simctl bootstatus "$udid" -b
    echo "Booted $name"
    shot="$OUT/screenshots/$(tr -cd '[:alnum:]' <<<"$name").png"
    xcrun simctl io "$udid" screenshot "$shot"
    echo "Screenshot $name: $(sips -g pixelWidth -g pixelHeight "$shot" | awk '/pixel/ {printf "%s ", $2}')"
    xcrun simctl shutdown "$udid"
    xcrun simctl delete "$udid"
  done
}

main "$@"
