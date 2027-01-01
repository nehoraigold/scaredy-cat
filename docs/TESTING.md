# Testing

Owner: **qa-engineer**.

## Strategy

| Level | What it covers | Location | Tools |
|---|---|---|---|
| Unit | Domain rules, parsing, state holders (with fake clock and haptics) | `test/domain`, `test/data`, `test/application`, `test/composition_root` | `flutter_test` |
| Widget | A screen or component reacting to state and user input | `test/ui` | `flutter_test` |
| Golden | The visual appearance of every screen and component state | `test/ui/golden/**` | `matchesGoldenFile` |
| Integration | Critical end-to-end flows (pick a movie → watch → haptic fires) | `integration_test/` | `integration_test` (later) |

Rules:
- **Test behavior, not implementation.** Assert on outcomes through public interfaces.
- **Use fakes, not mocks.** Hand-written fakes implement the domain interfaces. They are reused across tests, live in `test/fakes/`, and follow the same code standards as `lib/`.
- **No real time, network or platform calls in tests.** Inject a fake clock, a fake movie source and fake haptics.
- A `testWidgets` that builds a real movie reader passes `InlineMovieListDecoder` (`test/fakes/`), because the app's `BackgroundMovieListDecoder` uses `compute`, whose isolate never completes under `testWidgets`' fake async. Plain `test()` cases may run the background decoder for real (why: #326).
- While the Movies loading view shows, its dots tick, so `pumpAndSettle` times out: pump a fixed duration instead, and never turn on reduce motion just to settle (why: #326).
- Test names state the behavior: `'vibrates when playback reaches a jump scare'`.
- Every bug fix comes with a test that fails without the fix.
- CI splits test files across shards, so every test file must pass when run on its own (why: #232).
- `@TestOn('browser')` tests (for example `test/data/shared_preferences_store_web_test.dart`) exercise real browser APIs. `flutter test` skips them. Run them with `flutter test --platform chrome <file>` (DDC) and again with `--wasm`. CI runs them in the `browser-tests` job (see "CI gates").
- Golden tests live in test/ui/golden/ and are declared only with testGolden, which fixes a 360×640 surface at pixel ratio 1, loads real fonts through the folder's flutter_test_config.dart, and skips off Linux; regenerate goldens only on Linux with the pinned Flutter (why: #81, #24).

### Golden fonts

Flutter tests draw text with a placeholder font that renders every glyph as a solid block. `test/ui/golden/flutter_test_config.dart` runs before each test file in that folder and loads the real fonts through the helpers in `test/golden_fonts/`:
- `ManifestFontSource` reads every family in the test asset bundle's `FontManifest.json`. That is the app's bundled `BricolageGrotesque` (the display font) and `MaterialIcons` (from `uses-material-design`).
- `SdkRobotoFontSource` reads `Roboto-*.ttf` from `$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/`. Roboto is the theme's default text font on Android, and using the SDK's copy ties its version to the pinned toolchain, so no font files are committed.
- `loadFonts` registers each family with `FontLoader`.

If a font is missing, the config fails loudly instead of falling back to the placeholder font. Tests outside `test/ui/golden/` never run this config, so they keep the placeholder font.

Every golden is declared with `testGolden` (`test/ui/golden/golden_test_case.dart`):
- It fixes the surface to 360×640 (or the `surface` it's given) at pixel ratio 1, and resets the view afterwards.
- It hides the debug banner, parses every logo SVG first (`precache_logos.dart`) so goldens show the cat instead of an empty box, drives the UI to its state with `pumpState`, and compares the whole app (or the given `subject`) with `goldenFile`, relative to `test/ui/golden/`.
- Components are hosted in `GoldenFrame`, which gives them the real `AppTheme`, a `Scaffold` and an optional text scale. Screens are pumped through `AppHarness`, so they get the real app over fakes.
- Golden files are named `goldens/<screen-or-component>_<state>.png`. Pump to a settled frame before capturing, except for an infinite spinner, which gets a fixed pump.

`test/architecture/golden_location_test.dart` fails if `matchesGoldenFile` appears anywhere under `test/` except that helper, or if `testGolden` is called in a test outside `test/ui/golden/`.

**Skipped off Linux.** Real-font anti-aliasing differs between operating systems (0.3–1.7% on macOS). A tolerance big enough to absorb that would also hide real regressions, so goldens run only on Linux (`rendersGoldens` in `golden_host.dart`). Anywhere else they're reported as skipped, `flutter test` still passes, and `--update-goldens` writes nothing. CI is the judge.

**Regenerating.** Only for an approved UI change, and only on Linux with the pinned Flutter, like CI: `flutter test --update-goldens test/ui/golden`. A failed comparison writes diff images to `test/ui/golden/failures/`, which git ignores.

## Build modes

A dev build (`--dart-define=BUILD_MODE=dev`) adds Settings › Developer; a release build (no define) doesn't. Tests build both modes through `StartupInputs(buildMode: ...)` (or `StartupHarness.buildMode`) and `SettingsPlatform(buildMode: ...)`, never `kReleaseMode`. The release Settings goldens must not change because of dev-only work; dev-only UI gets its own goldens (why: #373).

## Acceptance test cases

At the `needs-test-plan` stage, QA writes numbered cases on the issue:

```
AC-1  Given a movie with a scare at 00:00:05
      When playback reaches 00:00:05
      Then a haptic alert fires once
```

The developer implements each case as a test whose name includes its ID (`'AC-1: ...'`). On review, QA checks that every case exists and passes.

## CI gates (`.github/workflows/ci.yml`)

Every PR and every push to `main` runs these jobs in parallel: `lint`, the `test` shards (after a few seconds of `plan-shards`), `android-build` and `browser-tests`. When `lint` and the shards finish, `verify` merges the coverage and runs the gate (why: #232).

Every job starts with `flutter pub get --enforce-lockfile`, which fails if `pubspec.lock` can't satisfy `pubspec.yaml` with the pinned SDK. It doesn't check the lockfile's `sdks:` section: the unchanged-files check does.

**`lint`:**
1. `dart format --set-exit-if-changed lib test tool`. Every top-level directory with committed Dart code must be in that list, and `test/tooling/format_scope_test.dart` enforces it.
2. `flutter analyze` (no warnings)
3. Committed files are unchanged (`git status --porcelain` is empty). This fails if an earlier step rewrote or created a file, such as the lockfile's `sdks:` block or a Flutter migration of `analysis_options.yaml`.

**`plan-shards`** counts the `*_test.dart` files under `test/` and sets the number of shards: one per 75 files, at least 4 and at most 8. So shards are added as the suite grows and each one's time stays about the same. Past 600 files the shards get slower instead: raise `MAX_SHARDS` in that job then. If it fails, no shard runs and `verify` fails.

**`test` (a matrix of the planned shards, `fail-fast: false` so every failing shard reports):**
1. `dart run tool/generate_coverage_imports.dart` (writes the gitignored coverage imports test, see below)
2. `dart run tool/list_test_shard.dart <index> <total>`, with the matrix's zero-based `strategy.job-index` and `strategy.job-total`, prints this shard's files: every `*_test.dart` under `test/`, sorted, dealt round-robin. So a new test file needs no CI edit, and changing the shard limits means editing only `plan-shards`. The tool fails on bad arguments or an empty shard, so a bad scan can't pass on no tests. It splits by file instead of using `flutter test --total-shards`, which splits the tests inside each file and so still compiles every file in every shard.
3. `flutter test --coverage <files>` (the list passes through `env:`)
4. Committed files are unchanged, as in `lint`.
5. Uploads `coverage/lcov.info` as the artifact `coverage-shard-<n>`, and fails if it's missing.

**`verify`** needs `lint` and `test`, but runs unless the run was cancelled: its first step fails unless both succeeded. That keeps the required check's name and makes it red, not skipped, when lint or a shard fails, because branch protection treats a skipped check as passed. It then generates the coverage imports, downloads every `coverage-shard-*` report, merges them with `dart run tool/merge_coverage.dart coverage/lcov.info coverage/shards/*/lcov.info`, runs `dart run tool/check_coverage.dart` (the coverage gate, see below) and uploads the merged report as the `coverage` artifact. The merge keeps one record per source file and sums the hit counts, because a `lib/` file loaded by several shards would otherwise count several times. It fails if an input report is missing. `test/tooling/verify_jobs_test.dart` fails if these four jobs drift.

**Android build:** the `android-build` job runs on every PR, in parallel with the test shards, so a broken native Android build (Gradle, AGP, Kotlin, the manifest or a plugin's native code) fails the PR (why: #151, #153). It sets up JDK 17 and the shared `setup-flutter` action, runs `flutter pub get --enforce-lockfile`, then `flutter build apk --debug`. Nothing is signed or uploaded. It has no `paths:` filter, because a skipped required check would stay pending forever, and any plugin change touches `pubspec.lock` anyway. Run the same build locally with JDK 17: `flutter build apk --debug`. This job doesn't cover iOS. `test/tooling/android_build_job_test.dart` fails if the job disappears or drifts.

**Browser tests:** the `browser-tests` job runs on every PR and push to `main`, in parallel with the test shards, so a web-only regression fails the PR (why: #174, #181). `dart run tool/list_browser_tests.dart` prints every file under `test/` whose top-level `@TestOn` selector names `browser` (not `!browser`), so a new browser test needs no CI edit. An empty scan fails the job, so a renamed annotation can't pass on no tests. The job then runs those files with `flutter test --platform chrome` (DDC) and again with `--wasm`, as separate steps, using the Chrome that `ubuntu-latest` ships with. Every browser test must pass on both: Flutter 3.50.4 ignores `!wasm` in a selector, so `browser && !wasm` still runs under `--wasm`. `test/tooling/browser_test_job_test.dart` fails if the job disappears or drifts.

**iOS build (`.github/workflows/ios-build.yml`):** a separate workflow on `macos-latest` that runs only when native iOS inputs change (`ios/**`, `tool/watch/**`, `pubspec.yaml`, `pubspec.lock`, `.github/actions/setup-flutter/**` or the workflow itself), on PRs and on `main`. Its `build` job runs `flutter pub get --enforce-lockfile` and `flutter build ios --debug --no-codesign`. It then fails if the build changed any committed file under `ios/`, such as a regenerated `ios/Podfile` or an Xcode project migration. It prints the diff and uploads the changed files as the artifact `ios-regenerated`: get them with `gh run download <run> -n ios-regenerated`, commit them and push. Linux can't build iOS, so `test/tooling/ios_deployment_target_test.dart` also checks on every PR that the Xcode project uses the pinned Flutter template's deployment target, `test/tooling/ios_swift_package_manager_test.dart` checks that CocoaPods stays removed, and `test/tooling/ios_scene_lifecycle_test.dart` checks that the app keeps the template's UIScene setup.

**Watch app tests (the `watch` job of `ios-build.yml`):** runs `bash tool/watch/test.sh` from the repo root after `flutter pub get`, next to `build`. While that script doesn't exist, the job prints a notice and passes. It isn't a required check, because the workflow's `paths:` filter keeps it from running on most PRs. The script, not the job, owns everything about the watch (why: #519):
- It creates and boots its own simulators, and looks up device types and runtimes by name, because the runner image changes.
- It exits 0 only if everything passed, within the job's 20-minute limit.
- It writes what's worth keeping to `build/watch/`, with screenshots in `build/watch/screenshots/`. The job uploads that folder as the artifact `watch-results`, also when the script fails, and fails if it's empty. Get it with `gh run download <run> -n watch-results`. Artifacts are public, so DerivedData goes in a temporary folder instead.
- It works in macOS's own bash 3.2.

`test/tooling/ios_watch_job_test.dart` fails if the job drifts.

**iPhone deploy script:** `test/tooling/deploy_ios/` runs the real `.claude/skills/deploy-ios/deploy.sh` in a temporary repository, with fake Mac tools first on `PATH` and none of the parent's variables or git config. It covers the checks before the build: the fake `fvm` always fails, so a run that passes them ends with `ERROR [build]`. Building, signing and installing need the owner's Mac. These tests need `bash`, `git` and `jq` (why: #519).

**Agent pipeline scripts:** `test/tooling/workflow_scripts/` tests the review-round cap and the failed-run retries of `agent-pipeline.yml`, the design approval gate of `agent.yml` and `agent-resume.yml`, the issue-claiming script that `agent.yml` runs (`.github/scripts/claim-next-issue.sh`), and the script that routes parked issues under the WIP caps (`.github/scripts/route-parked-issues.sh`), in the normal `flutter test` run (why: #401, #426, #427, #434). It also tests the steps of `agent-review.yml`, `agent.yml` and `ci.yml` that decide from a PR's changed files, which must fail when GitHub can't list them (why: #415). The two protected-path checks must also catch a file moved out of a protected folder (why: #425), and the UI check a file moved out of a UI or golden folder (why: #440). The check in `agent.yml` that fails a review with no verdict runs against each reviewer's labels, and `review_verdict_wiring_test.dart` compares its `if:` and inputs with the expected YAML, because a wrong one would turn the check off silently (why: #416). The merge gate, the `require-reviews` job of `agent-review.yml`, runs both its checks against every missing reviewer and approval, and `require_reviews_wiring_test.dart` compares the conditions and values that feed it with their exact text, so any edit to the gate must also change its test (why: #418). `WorkflowStep` reads a step's script, shell and limits from the YAML, and `runWorkflowStep` runs it in `bash` with the fake `gh` and `date` from `fake_bin/` first on `PATH` and none of the parent's variables, so it can't reach GitHub or a real token. If the job checks the repository out first, the step sees the real `.github/`, so it runs the real script. The fake `gh` filters lists by state, label, search term and author as the real one does. A request the test gives no response for fails, and a `failedPage` makes a query fail partway through. These tests need `bash` and `jq`. Only Actions can evaluate job outputs and `if:` conditions, so where one matters, a test reads it with `WorkflowJob` and checks its text: for example, a failed design check must give the agent no issue (why: #428).

**Toolchain:** every workflow installs Flutter **3.50.4**, pinned in `.github/actions/setup-flutter/action.yml` (why: #13). To bump it, open one dedicated PR that changes the version in that action, runs `flutter pub get`, `flutter analyze` and `flutter test` locally on the new version (for example with `fvm spawn <version>`), commits every file the tools rewrite (`pubspec.lock`, and any migration such as `analysis_options.yaml`), and updates the version named here and in `CLAUDE.md`. Compare the Android tooling versions, the iOS deployment target and the iOS scene setup with the new Flutter's app template and update them in the same bump. `test/tooling/toolchain_pin_test.dart` fails if the docs and the action disagree.

**Coverage gate:** on the merged report of every shard, `verify` runs `dart run tool/check_coverage.dart`, which fails when total line coverage of `lib/` is below `minimumLineCoveragePercent` in `tool/coverage/coverage_config.dart`, the only place it's defined. Run the same check locally:

```bash
dart run tool/generate_coverage_imports.dart && flutter test --coverage && dart run tool/check_coverage.dart
```

- **Every file counts.** `dart run tool/generate_coverage_imports.dart` writes `test/generated/coverage_imports_test.dart`, which imports every measured library in `lib/`, so a file no test touches counts as 0% instead of dropping out of the total. The file is gitignored and excluded from analysis, so no PR edits a shared list. Before it reads the report, `tool/check_coverage.dart` checks that file against `lib/` and fails, naming each file and saying to regenerate, when it's missing or stale. Rerun the generator after adding, moving or deleting a `lib/` file; a stale copy that imports a deleted file also stops `flutter test` from compiling it. Files with no executable lines (interfaces, enums, constants) don't appear in the report and don't affect the total.
- **Ratchet rule:** a PR that raises coverage raises the gate to the new floor (whole percent, rounded down) in the same PR. No PR lowers it. Lowering it needs the owner's approval through `needs-human`.
- **Exclusions:** only generated code may be listed in `excludedFromCoverage` (paths relative to `lib/`), with the reason in the PR that adds it.

## Release (CD)

*Not set up yet.* QA owns the plan. Signing credentials and store uploads stay behind a manual approval step and are never available to agents.

The version lives only in version: in pubspec.yaml (name+build). Before each store upload, a PR raises the build number by 1. The same PR raises the version name (semver) when user-visible changes ship since the last release. The owner asks for it, and it merges before the upload. Builds never pass --build-name or --build-number.
