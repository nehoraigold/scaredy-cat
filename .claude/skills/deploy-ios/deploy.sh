#!/usr/bin/env bash
# Builds ScaredyCat for iOS and installs it on the owner's iPhone.
# Usage: deploy.sh [PR number] [--dev] [--backend-url <url>]
#   PR number      default: the latest origin/main
#   --dev          a dev build, which adds Settings › Developer. Default: a release build.
#   --backend-url  default: `git config scaredycat.backendUrl`, or the bundled movie data if that isn't set.
#                  Pass '' to use the bundled movie data anyway.
set -euo pipefail

readonly BUNDLE_ID='com.nehoraigold.scaredycat'
readonly BACKEND_URL_SETTING='scaredycat.backendUrl'
work_dir=''
pr=''
backend_url=''
build_mode=''

fail() {
  echo "ERROR [$1]: $2" >&2
  exit 1
}

clean_up() {
  [[ -n "$work_dir" ]] || return 0
  git worktree remove --force "$work_dir/app" 2>/dev/null || true
  rm -rf "$work_dir"
}

parse_arguments() {
  backend_url="$(git config --get "$BACKEND_URL_SETTING" || true)"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --dev)
        build_mode='dev'
        shift
        ;;
      --backend-url)
        [[ $# -ge 2 ]] || fail usage '--backend-url needs a value'
        backend_url="$2"
        shift 2
        ;;
      *)
        [[ -z "$pr" && "$1" =~ ^[0-9]+$ ]] || fail usage 'expected [PR number] [--dev] [--backend-url <url>]'
        pr="$1"
        shift
        ;;
    esac
  done
}

# The app refuses to start with an invalid URL (see BackendUri), so catch that before the long build.
check_backend_url() {
  [[ -n "$backend_url" ]] || return 0
  [[ "$backend_url" =~ ^https://[^/?#[:space:]]+(/[^?#[:space:]]*)?$ && ! "$backend_url" =~ /v[0-9]+/*$ ]] ||
    fail backend-url 'expected only the backend address: https://<host>/, with no query, fragment or /v1'
}

check_tools() {
  local tool
  for tool in fvm pod jq gh xcodebuild; do
    command -v "$tool" >/dev/null || fail missing-tool "$tool isn't installed"
  done
}

# Storyboards only compile when the simulator runtime matching the SDK is mounted, even for a device build.
check_platform() {
  local name="$1" sdk="$2" error_code="$3" version
  version="$(xcrun --sdk "$sdk" --show-sdk-version)" ||
    fail "$error_code" "can't read the version of Xcode's $name SDK"
  [[ "$(xcrun simctl list runtimes)" == *"$name $version "* ]] ||
    fail "$error_code" "Xcode's $name $version platform isn't installed or isn't mounted"
}

check_watch_platform() {
  local commit="$1"
  git cat-file -e "$commit:ios/ScaredyCatWatch" 2>/dev/null || return 0
  check_platform watchOS watchos watch-platform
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
  local head is_fork
  if [[ -z "$pr" ]]; then
    git fetch -q origin main || fail fetch "can't fetch main"
    git rev-parse origin/main
    return
  fi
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
  local udid="$1" log="$2" pin='.github/actions/setup-flutter/action.yml' version
  version="$(sed -nE 's/.*flutter-version: *([0-9.]+).*/\1/p' "$pin")"
  run_logged "$log" fvm install "$version"
  run_logged "$log" fvm spawn "$version" pub get --enforce-lockfile
  run_logged "$log" fvm spawn "$version" build ios --release --config-only \
    --dart-define=BACKEND_URL="$backend_url" \
    --dart-define=BUILD_MODE="$build_mode" \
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
  parse_arguments "$@"
  check_backend_url
  check_tools
  check_platform iOS iphoneos ios-platform
  check_certificate
  work_dir="$(mktemp -d)"
  trap clean_up EXIT
  udid="$(find_iphone)"
  commit="$(resolve_commit)"
  check_watch_platform "$commit"
  log="$(mktemp -t deploy-ios)"
  git worktree add -q --detach "$work_dir/app" "$commit"
  echo "BUILDING: $(git log -1 --format='%h %s' "$commit")"
  echo "BUILD MODE: ${build_mode:-release}"
  echo "MOVIE DATA: ${backend_url:-bundled}"
  (cd "$work_dir/app" && build_app "$udid" "$log")
  install_app "$udid" "$work_dir/derived/Build/Products/Release-iphoneos/Runner.app" "$log"
  launch_app "$udid"
}

main "$@"
