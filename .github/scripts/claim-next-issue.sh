#!/usr/bin/env bash
# Picks the issue an agent stage should work on (the triggering issue, or the highest-priority
# oldest ready one in the queue), labels it in-progress, and writes its number
# and the claim time to $GITHUB_OUTPUT.
# An issue is ready when it isn't claimed or escalated and every "Depends on: #N" issue is closed.
# Prints nothing to the output when there is no work, so the caller skips the agent.
set -euo pipefail

: "${QUEUE_LABEL:?QUEUE_LABEL is required}"
readonly UNAVAILABLE_LABELS='["in-progress","needs-human","blocked"]'
readonly PRIORITIES=(P0 P1 P2 P3 "")
readonly AGENT_AUTHOR="app/claude"

wip_limit_reached() {
  [[ -n "${WIP_LIMIT:-}" ]] || return 1
  local open_prs
  open_prs=$(gh pr list --state open --author "$AGENT_AUTHOR" --json number --jq 'length')
  (( open_prs >= WIP_LIMIT ))
}

is_unclaimed() {
  [[ "$(gh issue view "$1" --json labels,state --jq \
    "(.state == \"OPEN\") and ([.labels[].name] | any(IN($UNAVAILABLE_LABELS[])) | not)")" == "true" ]]
}

dependencies_of() {
  gh issue view "$1" --json body --jq '.body' \
    | grep -iE '^[[:space:]]*depends on:' \
    | grep -oE '#[0-9]+' | tr -d '#' || true
}

has_open_dependency() {
  local dependency
  for dependency in $(dependencies_of "$1"); do
    if [[ "$(gh issue view "$dependency" --json state --jq '.state')" == "OPEN" ]]; then
      echo "Issue #$1 waits on #$dependency." >&2
      return 0
    fi
  done
  return 1
}

is_ready() {
  is_unclaimed "$1" && ! has_open_dependency "$1"
}

queue_candidates() {
  local priority args
  for priority in "${PRIORITIES[@]}"; do
    args=(--label "$QUEUE_LABEL")
    [[ -n "$priority" ]] && args+=(--label "$priority")
    gh issue list --state open "${args[@]}" --limit 100 \
      --search "-label:in-progress -label:needs-human -label:blocked" \
      --json number --jq 'sort_by(.number) | .[].number'
  done | awk '!seen[$0]++'
}

next_ready_in_queue() {
  local candidate
  for candidate in $(queue_candidates); do
    has_open_dependency "$candidate" || { echo "$candidate"; return; }
  done
}

pick_issue() {
  if [[ -n "${EVENT_ISSUE:-}" ]]; then
    is_ready "$EVENT_ISSUE" && echo "$EVENT_ISSUE"
  else
    next_ready_in_queue
  fi
}

main() {
  if wip_limit_reached; then
    echo "WIP limit of $WIP_LIMIT open agent PRs reached; leaving the queue alone."
    return
  fi

  local issue claimed_at
  issue=$(pick_issue || true)
  if [[ -z "$issue" ]]; then
    echo "Nothing ready in '$QUEUE_LABEL'."
    return
  fi

  claimed_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  gh issue edit "$issue" --add-label in-progress
  printf '%s\n' "number=$issue" "claimed_at=$claimed_at" >> "$GITHUB_OUTPUT"
  echo "Claimed issue #$issue from '$QUEUE_LABEL'."
}

main
