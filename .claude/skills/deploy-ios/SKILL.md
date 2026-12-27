---
name: deploy-ios
description: Build the iOS app on the owner's Mac and install it on their iPhone, from the latest main or from a PR. Also use it when the installed app has expired and no longer opens.
argument-hint: "[PR number]"
disable-model-invocation: true
---

# Deploy to the owner's iPhone

PR to build: $ARGUMENTS (if empty, build the latest `main`).

## 1. Run it

The iPhone must be unlocked, and connected by USB or on the same network as the Mac. Run this with a 10-minute timeout, leaving out the number for `main`:

```bash
.claude/skills/deploy-ios/deploy.sh <PR number>
```

It checks the setup, builds a signed release in a temporary worktree, installs it and opens it. The owner's checkout isn't touched. The build uses the bundled movie data.

## 2. If it stops

Each error starts with `ERROR [code]`. Fix what you can, then run it again. Never print the certificate name, the Apple ID or the phone's identifiers in an issue, PR or commit: this repo is public.

| Code | What to do |
|---|---|
| `missing-tool` | Install it with Homebrew. The formula for `pod` is `cocoapods`. |
| `ios-platform` | Run `xcrun simctl runtime list`. **Nothing for that version:** run `xcodebuild -downloadPlatform iOS` in the background (about 8.5 GB). **Listed as Ready:** it isn't mounted, so run `xcrun simctl runtime unmount <id>`, then `xcrun simctl runtime scan-and-mount`. **Also listed as "Duplicate of ...":** first run `xcrun simctl runtime delete <duplicate id> --keep-asset`. Both entries share one file, so never leave out `--keep-asset`. |
| `certificate` | Ask the owner to open Xcode → Settings → Accounts, sign in, and choose their team → Manage Certificates → + → Apple Development. |
| `no-iphone` | Ask the owner to unlock the phone and connect it by USB. Developer Mode must be on (Settings → Privacy & Security). |
| `many-iphones` | Ask the owner to disconnect the others. |
| `fork-pr` | Stop. An outsider's code must not run on the owner's Mac. |
| `usage`, `pr`, `fetch` | Check the PR number and the network connection. |
| `build` | Read the log it names. If the code is at fault, report the error and stop: don't fix app code here. |

If it says `NOT LAUNCHED`, the app is installed but iOS refused to open it:
- **Not explicitly trusted:** the owner goes to Settings → General → VPN & Device Management, taps the developer, then Trust. The phone needs internet.
- **Locked:** the owner unlocks the phone and opens the app.

## 3. Report

In two or three lines: the commit that was installed, whether it opened, and when the install expires. With a free Personal Team, a signing profile lasts 7 days. Xcode reuses it until it expires, so running this again earlier usually doesn't move the date. After it expires, running this again should create a new one.
