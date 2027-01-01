#!/usr/bin/env bash
# Installs Flutter $FLUTTER_VERSION (stable) into $FLUTTER_ROOT, unless the
# cache already restored it, and puts it on the PATH of later steps.
set -euo pipefail

: "${FLUTTER_VERSION:?}" "${FLUTTER_ROOT:?}" "${PUB_CACHE:?}"
base_url='https://storage.googleapis.com/flutter_infra_release/releases'

platform() {
  case "$RUNNER_OS" in
    Linux) echo linux ;;
    macOS) echo macos ;;
    *) echo "Unsupported runner OS: $RUNNER_OS" >&2; exit 1 ;;
  esac
}

dart_arch() {
  case "$RUNNER_ARCH" in
    X64) echo x64 ;;
    ARM64) echo arm64 ;;
    *) echo "Unsupported runner arch: $RUNNER_ARCH" >&2; exit 1 ;;
  esac
}

# Prints "<archive path> <sha256>" for the pinned stable release.
release_entry() {
  curl -fsSL --retry 3 "$base_url/releases_$(platform).json" |
    jq -er --arg v "$FLUTTER_VERSION" --arg a "$(dart_arch)" \
      '[.releases[] | select(.version == $v and .channel == "stable" and .dart_sdk_arch == $a)][0]
       // error("no stable Flutter \($v) for \($a)")
       | "\(.archive) \(.sha256)"'
}

download_and_extract() {
  local entry archive sha256 file parent
  # A plain assignment, not read < <(...), so set -e stops on jq's error.
  entry="$(release_entry)"
  read -r archive sha256 <<< "$entry"
  file="$RUNNER_TEMP/${archive##*/}"
  curl -fsSL --retry 3 -o "$file" "$base_url/$archive"
  echo "$sha256  $file" | shasum -a 256 -c -
  parent="$(dirname "$FLUTTER_ROOT")"
  mkdir -p "$parent"
  case "$file" in
    *.tar.xz) tar -xJf "$file" -C "$parent" ;;
    *.zip) unzip -q "$file" -d "$parent" ;;
  esac
  mv "$parent/flutter" "$FLUTTER_ROOT"
  rm -f "$file"
}

if [[ ! -x "$FLUTTER_ROOT/bin/flutter" ]]; then
  download_and_extract
fi

{
  echo "FLUTTER_ROOT=$FLUTTER_ROOT"
  echo "PUB_CACHE=$PUB_CACHE"
} >> "$GITHUB_ENV"
{
  echo "$FLUTTER_ROOT/bin"
  echo "$FLUTTER_ROOT/bin/cache/dart-sdk/bin"
  echo "$PUB_CACHE/bin"
} >> "$GITHUB_PATH"

"$FLUTTER_ROOT/bin/flutter" --disable-analytics
"$FLUTTER_ROOT/bin/flutter" --version
