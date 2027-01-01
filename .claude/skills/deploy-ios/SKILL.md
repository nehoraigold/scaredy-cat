---
name: deploy-ios
description: Build the iOS app on the owner's Mac and install it on their iPhone, from the latest main or from a PR. Also use it when the installed app has expired and no longer opens.
argument-hint: "[PR number] [dev] [backend URL]"
disable-model-invocation: true
---

# Deploy to the owner's iPhone

Request: $ARGUMENTS

It may name a PR to build (otherwise build the latest `main`), ask for a dev build, give a backend URL, or any mix of these.

## 1. Run it

The iPhone must be unlocked, and connected by USB or on the same network as the Mac. Run this with a 10-minute timeout, leaving out the number for `main`, `--dev` unless the owner asked for a dev (developer) build, and `--backend-url` unless the owner gave a URL:

```bash
.claude/skills/deploy-ios/deploy.sh <PR number> --dev --backend-url <url>
```

It checks the setup, builds a signed release in a temporary worktree, installs it and opens it. The owner's checkout isn't touched.

**Build mode:** a dev build adds Settings › Developer. It replaces the installed app, and so does the next release build. The `BUILD MODE` line shows which one it made.

**Movie data:** without `--backend-url`, the build uses the URL saved in the owner's local git config, or the bundled movie data if none is saved. The `MOVIE DATA` line shows which one it used.
- **Save a default,** only when the owner asks: `git config scaredycat.backendUrl <url>`. To remove it: `git config --unset scaredycat.backendUrl`.
- **Use the bundled data once** despite a saved URL: `--backend-url ''`.

## 2. If it stops

Each error starts with `ERROR [code]`. Fix what you can, then run it again. Never print the certificate name, the Apple ID, the phone's or watch's identifiers or the backend URL in an issue, PR or commit: this repo is public.

| Code | What to do |
|---|---|
| `missing-tool` | Install it with Homebrew. The formula for `pod` is `cocoapods`. |
| `ios-platform` | Run `xcrun simctl runtime list`. **Nothing for that version:** run `xcodebuild -downloadPlatform iOS` in the background (about 8.5 GB). **Listed as Ready:** it isn't mounted, so run `xcrun simctl runtime unmount <id>`, then `xcrun simctl runtime scan-and-mount`. **Also listed as "Duplicate of ...":** first run `xcrun simctl runtime delete <duplicate id> --keep-asset`. Both entries share one file, so never leave out `--keep-asset`. |
| `watch-platform` | The same steps as `ios-platform`, with `xcodebuild -downloadPlatform watchOS`. Only a commit with the watch app needs it. |
| `certificate` | Ask the owner to open Xcode → Settings → Accounts, sign in, and choose their team → Manage Certificates → + → Apple Development. |
| `no-iphone` | Ask the owner to unlock the phone and connect it by USB. Developer Mode must be on (Settings → Privacy & Security). |
| `many-iphones` | Ask the owner to disconnect the others. |
| `fork-pr` | Stop. An outsider's code must not run on the owner's Mac. |
| `backend-url` | Give only the backend's address, such as `https://<host>/`: HTTPS, with no query, fragment or `/v1`. If the owner didn't pass a URL, the saved one is wrong. |
| `usage`, `pr`, `fetch` | Check the PR number and the network connection. |
| `build` | Read the log it names. If the code is at fault, report the error and stop: don't fix app code here. |

If it says `NOT LAUNCHED`, the app is installed but iOS refused to open it:
- **Not explicitly trusted:** the owner goes to Settings → General → VPN & Device Management, taps the developer, then Trust. The phone needs internet.
- **Locked:** the owner unlocks the phone and opens the app.

## 3. Report

In two or three lines: the commit that was installed, whether it's a dev or release build, the movie data it uses, whether it opened, and when the install expires. With a free Personal Team, a signing profile lasts 7 days. Xcode reuses it until it expires, so running this again earlier usually doesn't move the date. After it expires, running this again should create a new one.
