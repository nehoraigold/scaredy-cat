#!/usr/bin/env bash
# Moves parked issues into the stage their "parked:<stage>" label names, as far as the WIP caps allow
# ("Limits" in docs/WORKFLOW.md): only $EVENT_ISSUE if it's set, otherwise every parked issue there's room for.
# Logs the counts, and writes routed=true to $GITHUB_OUTPUT if it moved anything.
# Any failed request fails the run, so an unknown answer never counts as "there's room".
set -euo pipefail

: "${DEVELOPER_CAP:?DEVELOPER_CAP is required}"
: "${PLANNING_CAP:?PLANNING_CAP is required}"
: "${READY_MINIMUM:?READY_MINIMUM is required}"
readonly SCRIPT_FOLDER="${BASH_SOURCE[0]%/*}"
readonly LIMITS="{\"developer\":$DEVELOPER_CAP,\"planning\":$PLANNING_CAP,\"ready_minimum\":$READY_MINIMUM}"

# Reads the issues and the PRs from stdin, because together they can be too long for an argument.
ask_wip_rules() {
  jq -rs -L "$SCRIPT_FOLDER" --argjson limits "$LIMITS" --argjson event "${EVENT_ISSUE:-null}" \
    "include \"wip\"; {issues: .[0], prs: .[1]} | $1"
}

route() {
  gh issue edit "$1" --add-label "$2" --remove-label "parked:$2" < /dev/null
  echo "Routed issue #$1 to $2."
}

main() {
  local issues prs admissions number stage
  issues=$(gh issue list --state open --limit 1000 --json number,labels,body)
  prs=$(gh pr list --state open --limit 1000 --json number,author,closingIssuesReferences)

  ask_wip_rules 'usage_line($limits)' <<< "$issues $prs"
  admissions=$(ask_wip_rules 'admissions($limits; $event)[] | "\(.number) \(.stage)"' <<< "$issues $prs")
  [[ -n "$admissions" ]] || return 0

  while read -r number stage; do
    route "$number" "$stage"
  done <<< "$admissions"
  echo "routed=true" >> "$GITHUB_OUTPUT"
}

main
