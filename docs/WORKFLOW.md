# Workflow

Owner: **coordinator**. Agents coordinate only through GitHub issues, PRs and labels. Each agent starts with no memory, so everything it needs must be written in the issue or PR.

## Issue pipeline

```
needs-triage ─▶ needs-design ─▶ needs-tech-plan ─▶ needs-test-plan ─▶ ready-for-dev ─▶ PR
(owner's rough   (skip if no UI;
 issues)          new UI or motion
                  waits for the owner's
                  approval)
```

| Label | Who acts | Output (as an issue comment) | Then |
|---|---|---|---|
| `needs-triage` | product-manager | The issue rewritten as a spec, with a priority; the owner's original text kept | → first stage that applies |
| `needs-design` | designer | UX flow, states (loading/empty/error), layout, tokens used | → `needs-tech-plan`, once the owner approves new UI or motion (see "Design approval") |
| `needs-tech-plan` | architect | Interfaces to add or change, files touched, layer placement, risks | → `needs-test-plan` |
| `needs-test-plan` | qa-engineer | Numbered acceptance test cases (Given/When/Then) | → `ready-for-dev` |
| `ready-for-dev` | developer | A PR that says `Closes #N` | label removed when the PR opens |

The owner files rough issues with `/open-issue` (or the GitHub issue templates), which adds `needs-triage`. `/add-idea` files a rough idea as an issue labeled `idea`, one issue per idea. The PM turns that issue into a spec or closes it with a reason at its daily grooming.

Bugs: QA or the PM files them with `bug` and a priority. A small, obvious fix goes straight to `ready-for-dev`. Anything that touches design or structure goes to `needs-tech-plan`.

**A new `P2` or `P3` issue is parked first.** Whoever files or triages it adds `parked:<first stage>` (for example `parked:needs-design`) instead of the stage label. The `route-parked` job in `agent-pipeline.yml` swaps it for the stage label straight away if there's room, or in a later sweep (see "Limits"). Agents never count the work themselves.

| Label on an issue | Meaning |
|---|---|
| `parked:needs-design`, `parked:needs-tech-plan`, `parked:needs-test-plan`, `parked:ready-for-dev` | Parked, and headed to that stage |
| No stage label and no `parked:` label | The owner said to wait, or the PM hasn't routed it yet. The automation leaves it alone. |

`P0`, `P1` and platform-only issues, the parts of a split issue, and the breaking-change fixes that a Flutter upgrade waits on get their stage label directly.

### Handoff rules

- The automation adds `in-progress` when an agent picks up an issue, and removes it when the issue closes. An agent never picks up an issue labeled `in-progress`, `needs-human` or `blocked`.
- To hand off, **first** remove your stage label and `in-progress`, **then** add the next stage label, as two separate commands. A handoff between stages is never parked. If you forget `in-progress`, `agent.yml` removes it when your run ends, and `agent-pipeline.yml` runs the pipeline again so the next stage isn't missed. The developer is the exception: after a successful run, its claim stays.
- Every handoff comment starts with a header: `**[PM] Triaged**`, `**[Designer] Design spec**`, `**[Architect] Tech plan**`, `**[QA] Test plan**`.
- Never skip a stage, with two exceptions: the PM may send an issue with no UI straight to `needs-tech-plan`, and the architect's dependency sweep sends Flutter and GitHub Actions upgrades straight to `needs-platform` (see "Platform changes").

### Design approval

**The owner approves every new design, and every new or changed motion, before anyone plans or builds it.**

| Needs approval | Doesn't (`design-minor`) |
|---|---|
| A new, moved or removed control, screen, sheet, flow or navigation | A change of color, shadow, spacing or size to something that exists |
| A different type of control (a switch becomes a list) | A small copy change |
| Any new or changed motion, however small, including on something that exists | |

**Motion** is anything that moves, resizes, fades or changes over time instead of at once. The owner can't judge it from stills, so a design that adds or changes it is never `design-minor` (why: #574).

When unsure, ask. A mockup approved as part of other work doesn't count as approval for this issue: use it, and still ask.

1. **The designer asks.** It posts the spec with mockups and a GIF of each new or changed motion (see "Screenshots"), then `**[Designer] Needs human:** Do you approve this design?`, and adds `needs-human`. The issue **stays in `needs-design`**.
2. **The owner can run `/design`,** which turns the design into a Claude Artifact and links it on the issue in a `**[Designer] Artifact**` comment, with the same version's images and source. The Artifact is private to the owner, so agents use the images and source. CI can't publish Artifacts, so this runs on the owner's Mac.
3. **The owner replies.**
   - **"Approved" alone:** `agent-resume.yml` adds `design-signed-off` and moves the issue to `needs-tech-plan`.
   - **Approved with comments** (the reply says "approve" or "approved", not negated, plus more, such as "A, approved" or "Approved, but make it smaller"): `agent-resume.yml` adds `design-signed-off-with-changes` and the issue stays in `needs-design`. The designer applies the comments, lists them in a new spec, and hands off to `needs-tech-plan` without asking again.
   - **Anything else:** the designer revises the design and asks again.

   The owner can also approve inside a `/design` session.

**The approved design** is the latest `**[Designer] Artifact**` comment, or the latest spec if that's newer. Where an Artifact comment differs from the spec, the Artifact comment wins.

**Minor changes** don't wait: the designer gives the reason in the spec, adds `design-minor` and hands off. If any part of the design adds or changes motion, the whole design waits.

**The automation enforces this.** `agent.yml` won't start a later stage on an issue that went through `needs-design` unless `design-signed-off`, `design-signed-off-with-changes` or `design-minor` was added since. It accepts the two sign-off labels only from the owner or `agent-resume.yml`, and any later owner reply replaces an approval with changes, and sends anything else back to `needs-design` with `needs-human`. An issue that returns to `needs-design` needs a new approval.

### Merge conflicts

GitHub doesn't run `pull_request` workflows on a PR that conflicts with `main`, so neither the reviewers nor `changes-requested` can reach it. Instead, `agent-find-conflicts.yml` finds open agent PRs that conflict and dispatches `agent-fix-conflicts.yml` for each. It runs after every merge, after every developer run, after every conflict fix, and in the pipeline sweep every 4 hours. Each PR gets at most one fix per version of `main`, so a conflict that a fix couldn't resolve doesn't start an endless loop. In that run, the developer merges `main` into the branch (see "Merge conflicts" in its role file). The owner can also run that workflow by hand, with a PR number.

### Failed runs

When an agent run fails (usually because the owner's Claude usage limit was reached), the pipeline sweep in `agent-pipeline.yml` recovers it. The sweep runs every 4 hours, after every merge, and when the owner answers a `needs-human`.
- **Issue stages:** `agent.yml` removes `in-progress` when the run fails (unless a later stage has claimed the issue since), so the sweep claims the issue again. The developer pushes its branch as it works and keeps one short `**[Developer] Progress**` comment on the issue, so the next run continues from there.
- **PR work** (reviews, addressing `changes-requested`, conflict fixes): the `retry-failed-runs` job re-runs the failed jobs. A review also counts as failed if it ends without a verdict (its approval label or `changes-requested` on the PR), even if the reviewer asked the owner. The job skips a run if the PR is closed, if a newer run or commit replaced it, if the work is no longer needed (`changes-requested` is gone, a reviewer already requested changes, or the conflict is resolved), if it already had 3 retries, or if it's more than 7 days old. While the PR has `needs-human`, reviews and feedback wait, but conflict fixes don't. The job's log gives the reason for every failed run it skips.
- **Scheduled runs** (`agent-schedule.yml`): the next scheduled run is the retry.
- **Unfinished developer runs:** a developer run on an issue counts as failed if it reaches its turn limit or the 55-minute time limit (an agent's GitHub token expires after an hour), or if it ends without a PR or a handoff. `retry-unfinished-run` in `agent-pipeline.yml` comments on the issue and runs the pipeline again straight away. On the 3rd time it adds `needs-human` instead. The owner's reply resets the count. Any other failure waits for the sweep.

### Dependencies

If an issue can't start until other issues are done, its **body** gets a line:

```
Depends on: #3, #4
```

When a tech plan changes files that another open issue's plan or PR also changes, the architect adds `Depends on:` for that issue, unless that issue already depends on this one. The automation won't hand the issue to any stage until every listed issue is closed. Each merge runs the pipeline straight away, so dependent work starts as soon as it's unblocked. This works only if the issue has a stage label (or a `parked:` label, if it's a new `P2` or `P3`), so add one even while it waits. Whoever first notices a dependency (the PM, the architect, QA or the developer) adds or extends that line by editing the issue body. **Don't use `blocked` for dependencies.** `blocked` is only for things outside the repo (an account, a backend change), and a human removes it.

### Splitting big issues

When an issue is too big for one developer run, the architect splits it into 2 to 4 issues linked with `Depends on:`, instead of planning it (see "Split what one run can't finish" in its role file). The original keeps the last part, so issues that depend on it still wait for everything. Each part gets its own plan, tests and PR based on `main`. **Don't stack PRs:** conflict checks compare PRs with `main` only, and a stack uses up the limit on open PRs.

### Platform changes

`.github/` (workflows, plus the actions and scripts they run) and `.claude/` (agent roles and skills) belong to the **platform-engineer**. It runs on the owner's machine with the owner's credentials, through `/platform`, and never in CI. The Claude GitHub App has no `workflows` permission. Inline checks in `agent.yml` and `ci.yml` also skip or fail any other agent's PR that touches these paths.

An issue whose whole change is under `.github/` or `.claude/` gets the `platform` label next to its stage label. It takes no room under the caps and is never parked (see "Limits").

When an issue needs a platform change:
1. The architect's tech plan marks which part is platform work.
2. The developer does everything else as usual. It pushes the branch, posts the platform change as a patch in an issue comment, removes `in-progress`, and adds `needs-platform`. It doesn't open the PR.
3. The platform engineer applies the patch to the developer's branch, opens the PR from the owner's account with the `platform` label, removes `needs-platform`, and handles any review feedback on that PR.
4. QA and the architect review platform PRs as usual, and the developer never works on them. **Exception:** when a platform PR changes a workflow that the review job itself runs (`agent.yml` or `agent-review.yml`), `claude-code-action` refuses to run until that change is on `main`. The review jobs then pass without reviewing anything, so the owner is the only reviewer. The platform engineer says so in the PR description. Changes to other workflows, such as `ci.yml` or `agent-pipeline.yml`, are reviewed as usual.

**Dependency upgrades:** the architect's weekly sweep checks every dependency (packages, the Flutter SDK, GitHub Actions, Android and iOS tooling) and files upgrade issues. Package and mobile-tooling upgrades go to the developer as usual. **Flutter and GitHub Actions upgrades** go through `needs-platform`. For example, the sweep files `Bump Flutter to X.Y.Z`. `/platform` changes the pin, regenerates the lockfile with fvm and runs the tests on the new version. If anything breaks, it files a developer issue for each breaking change, and the bump waits on them through `Depends on:`. These sweep-filed `needs-platform` issues are an exception to "Never skip a stage": they go straight to the platform engineer with no tech or test plan, because the upgrade procedure in `/platform` takes the place of both.

## PR review

When a PR opens or gets new commits, its approval labels are cleared and reviewers run in parallel:

| Reviewer | Checks | Runs on |
|---|---|---|
| qa-engineer | CI is green, every acceptance case has a test, tests assert behavior | every PR |
| architect | `docs/ARCHITECTURE.md` rules, layering, interfaces, line-level bugs, security, reliability | every PR |
| designer | Matches the design spec and the design docs (`docs/DESIGN.md` and the files it lists), golden images, accessibility | PRs that touch `lib/ui/`, `lib/screens/`, `lib/components/` |

The `require-reviews` job in `agent-review.yml` fails if a reviewer that should run doesn't start or, on an agent PR, doesn't approve. So an unreviewed commit never looks green. The one case it can't see is a PR that changes the workflows its reviewers run (see "Platform changes").

To skip the agent reviewers on a PR (for example the human's own workflow changes), add the `no-agent-review` label before it opens or before the next push.

Each reviewer posts **one** comment. The header is `**[Role] Approved**` or `**[Role] Changes requested**`, followed by numbered, actionable items that cite `file:line`. Then the reviewer adds either `<role>-approved` (`qa-approved`, `arch-approved`, `design-approved`) or `changes-requested`.

### Review items

Every item in a review starts with one of three kinds:
- **blocking:** must be fixed in this PR. Any blocking item means `changes-requested`.
- **follow-up:** worth doing, but not in this PR. **Before posting the review,** the reviewer files an issue with its type label (`tech-debt`, `bug`, `enhancement` or `ux`) plus `needs-triage`, so the PM sets the priority and routes it, or comments on an existing issue, and links it in the item. Deferring something without a link isn't allowed, because nobody would ever find it again. Review follow-ups don't count toward the architect's weekly cap.
- **nit:** optional polish. The author may ignore it, and nobody tracks it.

**A stale PR description is always blocking.** Decisions are recorded in the PR (see "Record decisions where they're made" in `.claude/agents/architect.md`), so the description must match what will actually merge: decisions, numbers, and departures from the plan.

### Re-reviews

Every push clears the approvals, so each reviewer looks again. To keep a PR from looping on new findings:
- **Every review records the commit it reviewed** in its header, for example `**[Architect] Approved** (reviewed at abc1234)`.
- **A re-review checks two things only:** whether the reviewer's own earlier blocking items were fixed, and the diff since the commit it last reviewed (`git diff <sha>..HEAD`).
- **New blocking items are allowed only** for problems that the new commits introduced, or for a real bug or security issue. Anything else found in unchanged code becomes a follow-up or a nit.
- A reviewer whose earlier review approved, and whose area the new commits didn't touch, approves again.

`changes-requested` sends the PR back to its author: the developer, or the platform engineer for PRs labeled `platform`. The author fixes every blocking item, applies the nits that are small and in scope, brings the PR description up to date, pushes, replies to the review comment listing what changed, and removes `changes-requested`.

**A PR is ready for the human when** CI is green and it has every approval label that applies.

### Auto-merge

**The human's approval merges an agent PR.** The agent that opens a PR turns on auto-merge right after, with `gh pr merge <N> --auto --squash`. GitHub then merges the PR once the human has approved it and the required checks pass. One of those is `require-reviews`, which passes only when every reviewer that applies has approved the latest commit, so approving early is safe.

- **A new push cancels the human's approval,** including a conflict fix. The human approves again after the new reviews.
- **An agent turns it on, never a workflow.** A merge made with a workflow's own token doesn't start other workflows, so `agent-on-merge.yml` wouldn't run.
- **Agents never approve a PR** and never use `--admin`.
- **The human's own PRs** (including `platform` PRs) are merged by hand. So is an agent PR that the human wants to merge despite a failed `require-reviews`.

## Escalation: `needs-human`

Add `needs-human` instead of guessing whenever:
- requirements are ambiguous or contradict each other,
- a decision belongs to the owner (scope, money, legal, store policy, privacy, deleting data),
- you'd need a secret, an account or production access,
- you've hit the same problem twice.

Post a comment `**[Role] Needs human:**` with **one specific question** and the options you see, giving your recommendation first. Remove `in-progress`, but **keep the stage label**, so the same stage continues from the answer.

A comment that starts with a `**[Role]` header is never the human's answer, even from their account: local skills such as `/platform` and `/design` comment from it.

The human answers with a comment from their own account or, on issues only, their delegate account (see "Trust boundary" in `CLAUDE.md`), and that's all they need to do. `agent-resume.yml` removes `needs-human` and runs the pipeline, and the next agent continues from the answer. If the issue has no stage label and no open PR, it also adds `needs-triage`, so the PM routes it. When a reviewer asks on a PR, the human replies with a comment, and the next sweep (within 4 hours) runs that reviewer again. On an agent PR, the human sends it back to the developer with a GitHub review that requests changes. The automation adds `changes-requested`, removes `needs-human` and starts the developer, who treats every comment in the review as blocking unless the human says it's optional. A review that only comments starts nothing. Adding `changes-requested` by hand works too.

## Writing style

Applies to every comment, issue and PR description. Agents and the owner read all of it, so each extra word costs time.

- **Lead with the outcome,** or with what the reader must do.
- **Write only what the next reader needs to act.** Link to an earlier comment instead of restating it.
- **Approvals:** the header, one line on what you checked, then any items. Don't list what passed.
- **Review items:** the problem, its effect and the fix, in 3 sentences or fewer.
- **Replies to reviews:** one line per item: fixed, skipped (why) or disagreed (why).
- **PR descriptions:** a summary of 5 bullets or fewer, then decisions, departures from the plan and anything unverified, then the other parts listed under "Conventions". Don't describe the diff file by file.
- **Specs and plans:** cover every required section, but write "none" where nothing applies. Give a reason only for a choice that isn't obvious.
- **Never cut** a decision, a risk, an unverified claim or an acceptance case to save words. Agents start with no memory, so what isn't written is lost.

## Screenshots

The owner reviews UI work from images, without running the app. Work with no visual effect skips this.

| When | Who | What |
|---|---|---|
| A PR changes how the UI looks | developer | Before and after images in the PR description, updated whenever the UI changes again |
| A design spec is posted | designer | A mockup of each main state, in the spec comment |
| A design adds or changes motion | designer | A GIF of it at real speed, in the spec comment, plus a slowed-down one when real speed is too fast to judge (usually under half a second) |
| A design waits for approval | the owner, with `/design` | A Claude Artifact, plus its images and source on the `screenshots` branch |
| A UI question goes to `needs-human` | whoever asks | An image of each option, next to the question |

`gh` can't attach images, so embed images that are already pushed: `![<state>](https://raw.githubusercontent.com/<owner>/<repo>/<commit SHA>/<path>)`. **Always use a full commit SHA, never a branch name,** so the image can't change or break later. The repo is public, so an image must never show anything private.

**PR images** are the PR's golden images. "After" uses the pushed commit that last changed them. "Before" uses the same path at the commit the branch started from (`git merge-base origin/main HEAD`), and new goldens have no "before". If no golden shows the change, add one.

**Mockups** (design specs and options) are rendered from throwaway Flutter code. Only the images are pushed, to the `screenshots` branch, which never merges:
1. Check that branch out under `build/`, which git ignores: `git worktree add build/screenshots screenshots`. If the branch doesn't exist yet: `git worktree add --orphan -b screenshots build/screenshots`.
2. Write `test/ui/golden/mockup_test.dart`. It has to be in that folder to get the real fonts. Declare each state with `testGolden('<state>', goldenFile: '../../../build/screenshots/issue-<N>/<state>.png', pumpState: ...)`, which renders at phone size (360×640) and pixel ratio 1. Pump a component inside `GoldenFrame`, or a screen through `AppHarness`, so it gets the app's theme. `testGolden` skips off Linux, so render mockups on Linux.
3. Run `flutter test --update-goldens test/ui/golden/mockup_test.dart`, always with that path so no real golden changes. Then look at each PNG.
4. Publish: `git -C build/screenshots add issue-<N>`, then commit and `git -C build/screenshots push -u origin screenshots`. If the push is rejected, run `git -C build/screenshots pull --no-rebase origin screenshots` and push again. Get the SHA for the URLs with `git -C build/screenshots rev-parse HEAD`.
5. Delete the throwaway test: `git clean -f test/ui/golden/mockup_test.dart`. Never commit it.

**GIFs** (motion, and anything else a GIF explains better than stills) follow the same steps, but declare each one with `testMotion` from `motion/motion_case.dart`:

```dart
testMotion(
  'opening search',
  gifFile: '../../../build/screenshots/issue-<N>/open_search.gif',
  pumpState: (tester) => ...,
  act: (motion) async {
    await motion.hold(const Duration(milliseconds: 600));
    await motion.tester.tap(...);
    await motion.record(const Duration(milliseconds: 400));
    await motion.hold(const Duration(milliseconds: 600));
  },
);
```

- **Slow version:** repeat it with `slowdown: 5` and a `_slow.gif` name. It goes next to the real-speed GIF, never instead of it.
- **Start the motion with a plain `tap`.** A helper that calls `pumpAndSettle` skips the whole animation.
- **Check `<name>_frames.png`,** the sheet of frames written beside the GIF, and embed it below the GIF, because agents can't watch a GIF.
- **Keep each GIF to one motion** of a second or two. Every frame is stored in full, about 40 KB at phone size.
- **A spec that replaces another embeds its GIFs too,** rendered again if the motion changed.

## Who decides

| Topic | Decides | Can veto |
|---|---|---|
| What to build, priority, scope | product-manager | human |
| New UI or motion | human (see "Design approval") | |
| Other UX and visual design | designer | human |
| Code structure, tech choices, security | architect | human |
| Whether quality is good enough to ship | qa-engineer | human |

Disagreements get one round of discussion on the issue. After that, the coordinator adds `needs-human`.

## Limits

- **Open PRs:** at most 3 agent PRs at once (the human's own PRs don't count). The developer doesn't start new work at the limit. Issues still being built don't count, so more than 3 PRs can end up open.
- **Developer cap:** at most 5 of `ready-for-dev` issues, issues the developer has claimed and open agent PRs together. An issue and its PR count once, and an open agent PR always counts. At the cap, every new `P2` and `P3` issue stays parked.
- **Planning caps:** at most 3 issues each in `needs-design`, `needs-tech-plan` and `needs-test-plan`. A full stage holds only the new `P2` and `P3` issues headed to it.
- **What counts:** only actionable issues, which means not labeled `needs-human` or `blocked`, and with no open `Depends on:`. Platform work (`needs-platform` or `platform`) never counts.
- **What the caps hold:** only parked issues. `P0`, `P1` and platform issues always go in, and so do handoffs, so a stage can go over its cap.
- **Pull:** when fewer than 2 `ready-for-dev` issues are waiting for the developer, the pipeline sweep routes in actionable parked issues, highest priority first, then oldest, until the caps are full.
- **Where the numbers are:** the `route-parked` job sets these caps and logs the current counts in its `WIP:` line.
- **Review rounds:** at most 3 per PR. A round is one addition of `changes-requested`. On the 3rd, `agent-pipeline.yml` doesn't start the developer: it adds `needs-human` and comments instead. The owner can merge as is, rule on what's open, or request changes in a GitHub review to send it back. That review, or removing `needs-human`, resets the count.
- **Stale work:** `in-progress` with no activity for 6 hours is released by the coordinator.

## Conventions

- Branches: `claude/<issue-number>-<short-slug>`.
- Commits: imperative mood (`Add playback clock interface`), one logical change each.
- PR description: `Closes #N`, a summary, the acceptance cases covered, before and after images for UI changes (see "Screenshots"). Keep it short (see "Writing style").
- Priority labels: `P0` broken or unsafe, `P1` next up, `P2` soon, `P3` nice to have.
