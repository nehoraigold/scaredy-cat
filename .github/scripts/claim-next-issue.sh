#!/usr/bin/env bash
# Picks the issue an agent stage should work on (the triggering issue, or the highest-priority
# oldest ready one in the queue), labels it in-progress, and writes its number
# and the claim time to $GITHUB_OUTPUT.
# An issue is ready when it isn't claimed or escalated and every "Depends on: #N" issue is closed.
# Prints nothing to the output when there is no work, so the caller skips the agent.
# Any failed request fails the run, so an unknown answer never counts as "ready" or as an empty queue.
# Bash ignores `set -e` inside conditions and $(...), hence the explicit `|| exit 1`.
set -euo pipefail

: "${QUEUE_LABEL:?QUEUE_LABEL is required}"
readonly UNAVAILABLE_LABELS='["in-progress","needs-human","blocked"]'
readonly PRIORITIES=(P0 P1 P2 P3 "")
readonly AGENT_AUTHOR="app/claude"

wip_limit_reached() {
  [[ -n "${WIP_LIMIT:-}" ]] || return 1
  local open_prs
  open_prs=$(gh pr list --state open --author "$AGENT_AUTHOR" --json number --jq 'length') || exit 1
  (( open_prs >= WIP_LIMIT ))
}

is_unclaimed() {
  local unclaimed
  unclaimed=$(gh issue view "$1" --json labels,state --jq \
    "(.state == \"OPEN\") and ([.labels[].name] | any(IN($UNAVAILABLE_LABELS[])) | not)") || exit 1
  [[ "$unclaimed" == "true" ]]
}

dependencies_of() {
  local body
  body=$(gh issue view "$1" --json body --jq '.body') || exit 1
  # No match isn't a failure: most issues have no dependencies.
  grep -iE '^[[:space:]]*depends on:' <<< "$body" | grep -oE '#[0-9]+' | tr -d '#' || true
}

has_open_dependency() {
  local dependencies dependency state
  dependencies=$(dependencies_of "$1") || exit 1
  for dependency in $dependencies; do
    state=$(gh issue view "$dependency" --json state --jq '.state') || exit 1
    if [[ "$state" == "OPEN" ]]; then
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
      --json number --jq 'sort_by(.number) | .[].number' || exit 1
  done | awk '!seen[$0]++'
}

# Checks each candidate's labels and state again, because GitHub's search can lag behind a change.
next_ready_in_queue() {
  local candidates candidate
  candidates=$(queue_candidates) || exit 1
  for candidate in $candidates; do
    if is_ready "$candidate"; then
      echo "$candidate"
      return
    fi
  done
}

pick_issue() {
  if [[ -n "${EVENT_ISSUE:-}" ]]; then
    if is_ready "$EVENT_ISSUE"; then echo "$EVENT_ISSUE"; fi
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
  issue=$(pick_issue)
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
