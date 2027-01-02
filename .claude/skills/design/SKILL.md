---
name: design
description: Turn designs waiting for the owner's approval into Claude Artifacts, link them on their issues, and revise them with the owner. Use when an issue in needs-design is waiting for approval.
argument-hint: "[issue number]"
disable-model-invocation: true
---

# Design run

Act as the **designer**. Read `.claude/agents/designer.md`, "Design approval" and "Screenshots" in `docs/WORKFLOW.md`, and `docs/DESIGN.md` and the files it lists for the screens you work on first.

Target: $ARGUMENTS (if empty, process every design that's waiting).

The CI designer can't publish Artifacts, because they need the owner's claude.ai login. This skill runs on the owner's Mac and does that part.

## 1. Find the work

```bash
gh issue list --state open --label needs-design --label needs-human --json number,title
```

Keep an issue only if both are true:
- Its latest `Needs human:` comment asks the owner to approve a design. Skip any other question.
- It has no `**[Designer] Artifact**` comment newer than its latest `**[Designer] Design spec**` or `Needs human:` comment. If a number was given, handle that issue even if it does.

If there's no work, say so in one line and stop. On a loop, stay quiet. Handle issues one at a time.

## 2. Build the Artifact

1. Read the issue, the latest spec, the owner's replies and the mockups. Look at the current goldens of every screen that changes (`test/ui/golden/goldens/`), and at any approved mockups and sources the issue links.
2. **Find the canvas.** If an earlier `**[Designer] Artifact**` comment links one, revise that canvas. Otherwise create one from the claude-artifacts server's **Design** type, titled `ScaredyCat #<N>: <short name>`, and follow the instructions it returns.
3. **Draw every main state in the spec** as a 390×844 artboard, using the values in `lib/ui/theme/` and `docs/DESIGN.md`. Show the whole screen, not only the new control. Make the new control work when tapped where that helps the owner judge it. If the spec leaves a real choice open, draw each option and label it.
4. **Keep to the spec.** If you change something to improve it, list the change in step 4's comment.
5. **Look at the result** and fix mistakes before you link it.

The Artifact stays private to the owner. Never put anything private in it, because its images and source go to a public repo.

## 3. Save this version to GitHub

The other agents can't open the Artifact, so GitHub must hold exactly what the owner sees. Do this for **every** version you link, before you link it.

Work in a temporary worktree of the `screenshots` branch, never in the owner's checkout:

```bash
git fetch -q origin screenshots
shots="$(mktemp -d)"
git worktree add -q --detach "$shots" origin/screenshots
```

- **Sources:** copy each artboard's `.dc.html` to `issue-<N>/source/`.
- **Images:** render each state to `issue-<N>/<state>.png`, then look at each one:
  ```bash
  .claude/skills/design/render.sh "$shots/issue-<N>/source/<artboard>.dc.html" "$shots/issue-<N>/<state>.png" ['<state as JSON>']
  ```
- **Publish:** commit, then `git -C "$shots" push origin HEAD:screenshots`. If it's rejected, fetch, merge `origin/screenshots` and push again. Never force-push.
- Note the commit SHA for the image links, then `git worktree remove --force "$shots"`.

## 4. Link it on the issue

First check that the issue still has `needs-design` and `needs-human`, and that nobody has commented since you read it. If the owner answered meanwhile, stop: the automation has it.

Post one comment. **The header matters:** `agent-resume.yml` would read a comment from the owner's account without a `**[Role]` header as the owner's answer.

```
**[Designer] Artifact**

[Open the design](<artifact url>) (only the owner can open it). Reply "Approved" (comments to apply are fine), or say what to change.

**Changes from the spec:** <one line each, or "none">

<an image of each state, by commit SHA>

<each of the spec's GIFs with its frame sheet, by commit SHA, if the design has motion>

Source: <link to issue-<N>/source at the commit SHA>
```

This comment replaces the spec as the approved design, so without the GIFs the motion would drop out of it. If the owner changed the motion in this session, render its GIFs again first, as described under "Screenshots" in `docs/WORKFLOW.md`, and publish them with this version's images in step 3. Write the throwaway test in a temporary worktree of `origin/main`, never in the owner's checkout, and give `gifFile` the full path `$shots/issue-<N>/<motion>.gif`.

Leave the labels alone. On a loop, stop here: **only the owner approves.**

## 5. Revise it with the owner

When the owner asks for changes in this session, revise the same canvas, then repeat steps 3 and 4.

When the owner clearly approves **the version you last linked**, in this session:
1. Comment `**[Designer] Design approved by the owner**` with a link to the approved `**[Designer] Artifact**` comment and any decision made on the way.
2. Move the issue on, in this order (the last label starts the architect):
   ```bash
   gh issue edit <N> --remove-label design-signed-off   # so that adding it again is recorded
   gh issue edit <N> --add-label design-signed-off
   gh issue edit <N> --remove-label needs-design,needs-human
   gh issue edit <N> --add-label needs-tech-plan
   ```

If the owner approves with comments in this session, apply them to the canvas and repeat steps 3 and 4, then move the issue on as above. List the applied comments in the approval comment.

Never add `design-signed-off` for any other reason. "Looks good, but…" with no approval is a change request.

## 6. Report

One line per issue: the number, the Artifact link, and whether it's waiting or approved.
