---
name: platform
description: Run the platform engineer locally. Applies changes to .github/ and .claude/ for issues labeled needs-platform, and addresses review feedback on PRs labeled platform, using the owner's GitHub credentials.
argument-hint: "[issue or PR number]"
disable-model-invocation: true
---

# Platform engineer run

Act as the **platform-engineer**. Read `.claude/agents/platform-engineer.md` first and follow it, especially "Guardrails you must keep".

Target: $ARGUMENTS (if empty, process the whole queue).

## 1. Find the work

```bash
gh issue list --state open --label needs-platform --json number,title
gh pr list --state open --label platform --label changes-requested --json number,title,headRefName
```

Skip any issue whose body has a `Depends on: #N` line naming an issue that's still open. Its turn comes when those close. If a number was given, handle only that issue or PR. If there's no work, say so in one line and stop. When running on a loop, stay quiet when there's nothing to do.

Handle items one at a time, PRs with feedback first, then issues from highest to lowest priority.

## 2. Work in a temporary worktree

Never touch the owner's checkout:

```bash
git fetch -q origin
dir="$(mktemp -d)"
git worktree add -q -B "<branch>" "$dir" "<start>"
```

- **Issue:** if the developer's branch exists (`git branch -r --list "origin/claude/<N>-*"`), `<branch>` is that branch and `<start>` is `origin/<branch>`. Otherwise `<branch>` is `platform/<N>-<slug>` and `<start>` is `origin/main`.
- **PR with feedback:** `<branch>` is the PR's head branch and `<start>` is `origin/<branch>`.

## 3. Bring the branch up to date

An existing branch has usually fallen behind while it waited for you. Merge `main` into it before changing anything, so your edits apply to the current files:

```bash
git -C "$dir" merge --no-edit origin/main
```

**Merge, never rebase.** Force-pushing isn't allowed, and the branch may already have a PR. Resolve any conflicts as follows:

- **`pubspec.lock`:** regenerate it with the pinned Flutter, never pick lines by hand. First resolve any `pubspec.yaml` conflict. Then take `main`'s lockfile and let pub apply the branch's `pubspec.yaml` to it, with `$v` read from the pin as shown in your role file:
  ```bash
  git -C "$dir" checkout origin/main -- pubspec.lock && (cd "$dir" && fvm install "$v" && fvm spawn "$v" pub get)
  ```
  Only if fvm can't install the pinned version, resolve each conflict section by hand:
  - **A package block:** keep it only if `main`'s lockfile has it, or the branch's `pubspec.yaml` deliberately adds a dependency that needs it.
  - **A version line:** take the branch's version when the branch's purpose is aligning the toolchain or SDK. Otherwise take `main`'s.
  - **Check what you dropped:** list the dropped packages and confirm that none of them is in `main`'s lockfile (`git show origin/main:pubspec.lock`).
  - **Say so in the PR:** note that the lockfile was resolved by hand and that CI's `flutter pub get --enforce-lockfile` step is the check.
- **Code and other docs:** keep what both sides meant to do. If that needs a product, design or architecture decision, stop. Comment on the issue `**[Platform] Needs human:**` with the conflict and the options, and leave `needs-platform` on it.

## 4. Make the change

- **Issue:** read the issue body, the tech plan, the test plan and every comment. Apply the developer's patch if there is one (`git apply`). If it doesn't apply cleanly because the files changed after the merge, make the same edits by hand against the current files. Otherwise implement the platform part of the tech plan. Change only what the plan needs.
- **PR feedback:** fix every **blocking** item in the latest `Changes requested` comments, apply **nits** that are small and in scope, leave **follow-ups** (they're tracked in issues), and update the PR description to match what will merge (see "Review items" in `docs/WORKFLOW.md`). Reply to each comment with what changed, then remove `changes-requested`.

Verify as described in your role file, including that every check or test named in the issue's test plan still holds after the merge. Then commit with an imperative message that references the issue (for example `Pin Flutter in CI via shared setup action (#13)`).

### Flutter upgrades (issues titled `Bump Flutter to X.Y.Z`)

The architect's weekly sweep files these when a newer stable Flutter exists. Work on the branch `platform/<N>-flutter-<X.Y.Z>`, starting from `origin/main`:

1. **Follow the bump procedure** under "Toolchain" in `docs/TESTING.md`. It's the single source for which files to change and commit. Run the tools through fvm: `fvm install X.Y.Z`, then `fvm spawn X.Y.Z pub get` (never `upgrade`: package upgrades are separate issues), `analyze` and `test`, plus the `dart format` check. To find every place that names the old version, run `git grep -n "<old version>" -- ':!pubspec.lock'`.
2. **Check the tree is clean** after running the tools again, the same way CI's last gate checks it (`git status --porcelain`).
3. **If the new version breaks the code,** don't change Dart code yourself: that's the developer's job, and the developer can't work on platform PRs.
   - File one issue per breaking change with `tech-debt`, the bump issue's priority and `needs-tech-plan`. Include the failing output, and an acceptance criterion that the fix works on both the current pin and X.Y.Z wherever that's possible.
   - Add those issues to the bump issue's `Depends on:` line and comment `**[Platform] Waiting on breaking-change fixes**`.
   - Leave `needs-platform` on the bump issue and stop. It becomes ready again once the fixes merge.
4. **If everything passes,** open the PR as below. In the body, link the release notes (https://docs.flutter.dev/release/release-notes) and list the packages that moved in the lockfile. This PR changes `.github/actions/`, not a workflow, so QA and the architect can review it.

### GitHub Actions upgrades

Update every `uses:` reference to the new version in one commit, across all of `.github/`. Always pin the full commit SHA with the exact version in a comment (`owner/repo@<SHA> # vX.Y.Z`), because a tag can be moved to different code. Get the SHA from the release tag with `gh api repos/<owner>/<repo>/commits/<tag> --jq .sha`. Read each action's release notes for renamed or removed inputs, and adjust them. If the upgrade touches a workflow, the agent reviewers can't run on the PR (see step 5), so list each breaking change you handled in the PR body for the owner.

## 5. Push and open the PR

```bash
git -C "$dir" push -q origin "<branch>"
gh pr list --head "<branch>" --state open --json number   # reuse an existing PR if there is one
gh pr create --head "<branch>" --base main --label platform --title "<title>" --body-file <tmp-file>
```

- Keep the PR body current on every push: it's the record of what was decided. It includes `Closes #N`, a summary, and a **Guardrails** line: either "unchanged" or each guardrail change the owner confirmed.
- If the PR changes a workflow the review jobs run (listed in `docs/WORKFLOW.md`, "Platform changes", step 4), add a line to the body: **"Agent reviewers can't run on this PR: `claude-code-action` skips PRs that change the workflows its job runs until they're on `main`. Please review it yourself."** Their checks will show green without a review. Changes to other workflows get normal agent reviews.
- **Don't** add `no-agent-review`: QA and the architect review platform PRs. The `platform` label lets them do that and keeps the developer off the PR.
- On the issue, remove `needs-platform`, leave `in-progress` until the PR merges, and comment `**[Platform] Applied**` with the PR link.

## 6. Clean up and report

`git worktree remove --force "$dir"` and `git branch -D "<branch>"` (the local copy only). Then report one line per item: the issue or PR, what changed, and the PR link.

Never merge. The owner merges.
