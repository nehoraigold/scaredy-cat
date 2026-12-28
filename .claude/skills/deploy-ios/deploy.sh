#!/usr/bin/env bash
# Builds ScaredyCat for iOS and installs it on the owner's iPhone.
# Usage: deploy.sh [PR number]   (default: the latest origin/main)
set -euo pipefail

readonly BUNDLE_ID='com.nehoraigold.scaredycat'
work_dir=''

fail() {
  echo "ERROR [$1]: $2" >&2
  exit 1
}

clean_up() {
  [[ -n "$work_dir" ]] || return 0
  git worktree remove --force "$work_dir/app" 2>/dev/null || true
  rm -rf "$work_dir"
}

check_tools() {
  local tool
  for tool in fvm pod jq gh xcodebuild; do
    command -v "$tool" >/dev/null || fail missing-tool "$tool isn't installed"
  done
}

# Storyboards only compile when the simulator runtime matching the SDK is mounted, even for a device build.
check_ios_platform() {
  local sdk
  sdk="$(xcrun --sdk iphoneos --show-sdk-version)"
  [[ "$(xcrun simctl list runtimes)" == *"iOS $sdk "* ]] ||
    fail ios-platform "Xcode's iOS $sdk platform isn't installed or isn't mounted"
}

check_certificate() {
  [[ "$(security find-identity -v -p codesigning)" == *'Apple Development'* ]] ||
    fail certificate 'no valid Apple Development certificate in the keychain'
}

# Prints the UDID of the only reachable iPhone.
find_iphone() {
  local json="$work_dir/devices.json" udids
  xcrun devicectl list devices --json-output "$json" >/dev/null
  udids="$(jq -r '.result.devices[]
    | select(.hardwareProperties.deviceType == "iPhone")
    | select(.connectionProperties.pairingState == "paired")
    | select(.connectionProperties.tunnelState != "unavailable")
    | .hardwareProperties.udid' "$json")"
  [[ -n "$udids" ]] || fail no-iphone 'no paired iPhone is reachable'
  [[ "$udids" != *$'\n'* ]] || fail many-iphones 'more than one iPhone is reachable'
  echo "$udids"
}

# Prints the commit to build. A fork's PR would run an outsider's code on this Mac, so it's refused.
# Bash drops `set -e` inside $(...), so each fetch needs its own check.
resolve_commit() {
  local pr="$1" head is_fork
  if [[ -z "$pr" ]]; then
    git fetch -q origin main || fail fetch "can't fetch main"
    git rev-parse origin/main
    return
  fi
  [[ "$pr" =~ ^[0-9]+$ ]] || fail usage 'expected a PR number'
  read -r head is_fork < <(gh pr view "$pr" --json headRefOid,isCrossRepository \
    --jq '"\(.headRefOid) \(.isCrossRepository)"') || fail pr "can't read PR #$pr"
  [[ "$is_fork" == false ]] || fail fork-pr "PR #$pr comes from a fork"
  git fetch -q origin "$head" || fail fetch "can't fetch PR #$pr"
  echo "$head"
}

run_logged() {
  local log="$1"
  shift
  "$@" >>"$log" 2>&1 || {
    grep -E 'error:|Error' "$log" | sort -u | head -20 >&2 || true
    fail build "see the full log: $log"
  }
}

# xcodebuild does the build because, unlike `flutter build`, it can register the phone.
build_app() {
  local udid="$1" log="$2" pin='.github/actions/setup-flutter/action.yml' version app_version
  version="$(sed -nE 's/.*flutter-version: *([0-9.]+).*/\1/p' "$pin")"
  app_version="$(sed -nE 's/^version: *([^ ]+).*/\1/p' pubspec.yaml)"
  run_logged "$log" fvm install "$version"
  run_logged "$log" fvm spawn "$version" pub get --enforce-lockfile
  run_logged "$log" fvm spawn "$version" build ios --release --config-only \
    --dart-define=APP_VERSION="$app_version" \
    --dart-define=GIT_COMMIT="$(git rev-parse --short=7 HEAD)" \
    --dart-define=BUILD_TIME="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  run_logged "$log" xcodebuild build -workspace ios/Runner.xcworkspace -scheme Runner \
    -configuration Release -destination "id=$udid" -derivedDataPath "$work_dir/derived" \
    -allowProvisioningUpdates -allowProvisioningDeviceRegistration
}

print_expiry() {
  local utc epoch
  utc="$(security cms -D -i "$1/embedded.mobileprovision" 2>/dev/null | plutil -extract ExpirationDate raw -)"
  epoch="$(date -j -u -f '%Y-%m-%dT%H:%M:%SZ' "$utc" +%s)"
  echo "EXPIRES: $(date -r "$epoch" '+%A %Y-%m-%d %H:%M')"
}

install_app() {
  local udid="$1" app="$2" log="$3"
  run_logged "$log" xcrun devicectl device install app --device "$udid" "$app"
  echo 'INSTALLED'
  print_expiry "$app"
}

# The app is already installed here, so a refused launch (locked phone, untrusted developer) isn't a failure.
launch_app() {
  local output
  if output="$(xcrun devicectl device process launch --device "$1" "$BUNDLE_ID" 2>&1)"; then
    echo 'LAUNCHED'
  else
    echo 'NOT LAUNCHED:'
    grep 'NSLocalizedFailureReason' <<<"$output" | tail -1 || echo "$output"
  fi
}

main() {
  local udid commit log
  cd "$(git rev-parse --show-toplevel)"
  check_tools
  check_ios_platform
  check_certificate
  work_dir="$(mktemp -d)"
  trap clean_up EXIT
  udid="$(find_iphone)"
  commit="$(resolve_commit "${1:-}")"
  log="$(mktemp -t deploy-ios)"
  git worktree add -q --detach "$work_dir/app" "$commit"
  echo "BUILDING: $(git log -1 --format='%h %s' "$commit")"
  (cd "$work_dir/app" && build_app "$udid" "$log")
  install_app "$udid" "$work_dir/derived/Build/Products/Release-iphoneos/Runner.app" "$log"
  launch_app "$udid"
}

main "$@"
