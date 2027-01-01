#!/usr/bin/env bash
# Prints where the pinned Flutter and the pub cache live, as step outputs.
set -euo pipefail

version="${1:?usage: paths.sh <flutter version>}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Bad Flutter version: $version" >&2; exit 1; }

{
  echo "version=$version"
  echo "flutter-root=$RUNNER_TOOL_CACHE/flutter/$version"
  echo "pub-cache=$HOME/.pub-cache"
} >> "$GITHUB_OUTPUT"
