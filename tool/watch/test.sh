#!/usr/bin/env bash
# Throwaway for #519 (AC-13): writes a file, then fails. The job must fail and still upload watch-results.
set -euo pipefail
mkdir -p build/watch
echo "written before the failure" > build/watch/failing-run.txt
exit 1
