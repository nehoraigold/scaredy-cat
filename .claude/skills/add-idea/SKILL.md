---
name: add-idea
description: Save one or more rough ideas as GitHub issues labeled `idea`, for the product manager to spec or decline at its daily grooming.
argument-hint: <idea text>
disable-model-invocation: true
---

# Add an idea

Save the owner's idea(s) as GitHub issues labeled `idea`, one issue per idea. The product-manager agent turns each one into a spec, or declines it, at its daily grooming. For something that should start now, the owner uses `/open-issue` instead.

Idea(s): $ARGUMENTS

## Steps

1. **Get the idea.** If nothing was given above, ask for it in one short question. Several separate ideas in one message become several issues.

2. **Write it in the owner's words.** The title is the idea in a few plain words. The body is the owner's text with only typos fixed. Don't expand it, add requirements, or turn it into a spec: that's the PM's job. Don't ask for confirmation.

3. **Check for duplicates:** `gh issue list --state open --search "<2-3 key words>"`. If an open issue clearly covers the same idea, show it and ask whether to add a comment there instead.

4. **Create the issue.** Write the body to a temporary file first, so quotes and backticks survive:
   ```bash
   gh issue create --title "<title>" --body-file <tmp-file> --label idea
   ```
   Add no other label: a stage label would start an agent straight away.

5. **Report in one line:** the issue link(s), and that the PM picks ideas up at its daily grooming. To start it now, the owner can run the **Agent schedule** workflow with role `product-manager`.
