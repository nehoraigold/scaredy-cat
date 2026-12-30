---
name: status-report
description: Concise, actionable status of the agent team for the owner. Shows what needs the owner's attention first, then one line of counts and any problems. Read-only. Use when the owner asks where things stand or what needs them.
---

# Status report

Tell the owner, in **15 lines or fewer** (not counting blank lines), what needs them and whether anything is wrong. This skill is **read-only**: never add labels, comment, dispatch or merge.

## 1. Gather (run these in parallel)

```bash
gh run list --workflow ci.yml --branch main --limit 1 --json conclusion,status,url
gh pr list --state open --json number,title,author,labels,mergeable,autoMergeRequest,url
gh issue list --state open --limit 200 --json number,title,labels,body,url,updatedAt
gh issue list --state open --label needs-human --json number,title,url
gh pr list --state open --label needs-human --json number,title,url
gh run list --limit 50 --json workflowName,conclusion,createdAt,url
gh pr list --state merged --limit 20 --json number,title,mergedAt
```

For each open PR, also run `gh pr checks <N>`. For each item labeled `needs-human`, read the last `Needs human` comment to get the question.

## 2. Decide what needs the owner

Include an item only when the owner is the one who has to act:

| Action | When |
|---|---|
| **Fix main** | The latest `ci.yml` run on `main` failed |
| **Approve #N**, or **Merge #N** if it has no `autoMergeRequest` (approving merges it otherwise) | CI is green, the PR is mergeable, it has `qa-approved` and `arch-approved`, it has `design-approved` too if a `design / run` check ran, and it has no `changes-requested` or `needs-human` |
| **Review #N yourself** | A `platform` PR that changes a workflow the review jobs run (listed in `docs/WORKFLOW.md`, "Platform changes", step 4), has green CI, is mergeable, and has no `changes-requested` or `needs-human`. Don't require approval labels: the agent reviewers can't review it. Use this row instead of Merge. |
| **Approve design #N** | The issue has both `needs-design` and `needs-human`, and its last `Needs human` comment asks for approval of a design. Link the latest `**[Designer] Artifact**` comment's Artifact, or say "run /design for an Artifact" if there's none. |
| **Answer #N** | Any other issue or PR with `needs-human`. Quote the question in 12 words or fewer. |
| **Run /platform** | An open `needs-platform` issue has no open `Depends on:` issue, or a `platform` PR has `changes-requested`. Skip any that has `in-progress` or `needs-human`. |
| **Look at a failed run** | An agent workflow (`Agent *`) run failed in the last 24 hours. Leave out `Agent review` runs on PRs with `changes-requested`: `require-reviews` fails there on purpose. Group them into one line with a count. |

Order by impact: **Fix main**, then **Approve** and **Merge** (P0/P1 work and PRs that other issues depend on first), then **Approve design**, then **Answer**, then the rest. If several PRs must merge in a particular order (for example, one would conflict with another), say so in their lines.

## 3. Report

Use exactly this shape. Leave out any section that's empty:

```
## Status · <date, time>

**Needs you (<n>)**
1. <Verb> [#N](url): <why, in 10 words or fewer>

**In flight:** <a> PRs in review · <b> in development · <c> queued · <d> waiting on dependencies

**Problems:** <only real problems, comma-separated>

**Merged (24h):** <count> PRs (latest: #N, #N, #N)
```

Put a blank line between sections so the report is easy to scan.

- **In flight counts:** PRs in review = open PRs not listed under Needs you. In development = issues with `in-progress` and no open PR yet. Queued = issues in a stage label without `in-progress` and with no open `Depends on:` issue. Waiting on dependencies = issues with an open `Depends on:` issue.
- **Problems:** red CI on `main`, failed agent runs, an issue `in-progress` for more than 6 hours with no PR, a PR at the review-round cap. Write "none" only if the owner asked about problems.
- If nothing needs the owner, the first line after the title is **All clear: nothing needs you.**
- No other prose, no recommendations beyond the listed actions, no repeating the counts as lists. Offer detail only if the owner asks.
