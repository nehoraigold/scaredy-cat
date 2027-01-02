# Architecture

Owner: **architect**. Every PR must follow these rules. Reviewers reject PRs that break them.

This doc holds only current rules and the target design: the layers and the rules. Classes are recorded in tech plans and in the code. Decisions are recorded in tech plans and PRs, and a lasting one becomes one line here ending with `(why: #N)` (why: #40). A new rule line goes in the section about its topic, not at the end of the file, so two PRs rarely add lines at the same spot.

## Principles

The goal is code that is **modular, encapsulated, easy to change, readable and testable**. Every rule below serves that goal.

### SOLID

- **Single responsibility.** A class has one reason to change. Selecting a movie, running a playback clock and firing haptics are three classes, not one.
- **Open/closed.** Extend behavior by adding implementations, not by editing `switch`/`if` chains. Example: a new alert type is a new `JumpScareAlert` implementation.
- **Liskov substitution.** Every implementation honors its interface's contract. Fakes in tests behave like the real thing.
- **Interface segregation.** Keep interfaces small and client-specific. Prefer `MovieReader` over a `MovieRepository` with fifteen methods.
- **Dependency inversion.** High-level code depends on abstractions. Concrete implementations are created only in the composition root (`lib/main.dart` or `lib/composition_root/`) and passed in through constructors.

### Interface-first

When adding a capability, write the abstract contract first (`abstract interface class`). Then write the tests against it, and only then the implementation. The contract lives with its consumer (the domain), not with its implementation.

### DRY

Every piece of knowledge has one home. Formatting, parsing, constants, theme values and JSON keys are each defined once. Two duplicates means extracting a shared piece. Do not wait for a third.

### Clean code

- **Names say what things are and do.** `PlaybackClock.elapsed`, not `currTime`. Booleans read as questions: `isPlaying`. Avoid abbreviations.
- **Small functions:** about 20 lines or fewer, one level of abstraction each, three parameters or fewer (use a parameter object beyond that).
- **Small files:** 150 lines or fewer (checked by test), **one public type per file**, with the file named after the type (`playback_clock.dart` → `PlaybackClock`).
- **Minimal comments.** Code explains *what*; a comment may explain *why* when the reason isn't obvious. No commented-out code, no `TODO`s without an issue number, no doc comments that restate the name.
- **No magic values.** Durations, sizes, colors and strings go in named constants or the theme.
  - Design values live only in lib/ui/theme/ as token classes (AppSpacing, AppRadius, AppSizes, AppColors, AppGradients, AppTypography, AppMotion) or ThemeData; test/design_token_rules_test.dart rejects Colors.*, font family strings and numeric spacing, size or radius literals elsewhere in lib/ui/ (why: #21).
  - A new spacing or size token that only one screen or component uses goes in that screen's or component's App…Layout class, never in AppSpacing or AppSizes, which hold the scale and what several of them share (why: #486).
  - Colors, gradients, shadows and edges come from one AppLook in the ThemeData, derived from one AppPalette whose defaults are today's AppColors; widgets read them only through AppLook.of(context) and its ColorScheme, painters take them as parameters and compare them in shouldRepaint, and test/design_token_rules_test.dart rejects anything in lib/ outside lib/ui/theme/ that bypasses it (why: #50, #199, #541).
  - A change of look shows in one frame: an implicit animation that takes a color is keyed by the look, and AppTheme gives Material buttons no animation (why: #541).
  - Bundled fonts live in assets/fonts/<family>/ with their license file, and only AppTypography names a font family (why: #199).
  - Display-font styles are built only through AppTypography's display factory, which sets opsz to the font size (clamped 12–96) and wght to the weight via DisplayAxes; never change a display style's fontSize with copyWith (why: #245).
  - A jump scare type's label, icon and color come only from JumpScareTypeStyle, and an icon always has its word beside it, so color is never the only difference between types (why: #104, #108).
- **Immutability by default:** `final` fields, `const` constructors, models that never change after creation.
- **Explicit errors.** No silent `catch`, no `print`. Failures are modeled (sealed result types or typed exceptions) and shown to the user.
  - A port reports failures as one `sealed` exception base that its implementations translate every expected error into. The subtypes share the base's file, the only exception to one public type per file (why: #4).
  - A data adapter decides which caught errors become its port's failures only through PlatformErrorFilter: any Exception, and on web any thrown value that isn't a Dart Error, since browser errors don't implement Exception (why: #180).
- **Widgets are thin.** A widget renders state and forwards user intent. Logic lives in plain Dart classes that can be unit-tested without Flutter.
  - Layout that must not move when the keyboard opens reads MediaQuery.viewPaddingOf, never paddingOf, and the bottom bar's inset is one continuous max of the keyboard and resting gaps, never a switch on keyboard visibility (why: #231).
  - A widget inside AppShell learns whether the keyboard is up only from KeyboardVisibility.isUpOf, never from MediaQuery.viewInsetsOf, which is always 0 inside a Scaffold's body (why: #481).
  - A tap that pushes or pops a route acts only when ModalRoute.isCurrentOf is true, so two taps in one frame act once (why: #254).
  - Pull to refresh is built only with PullToRefreshScrollView, whose own sliver never vibrates or plays a sound and also exposes the refresh as a custom semantics action; dates are formatted with intl only in lib/ui/formatting/, in the device locale (why: #266).

### Enforcement

The lint baseline is `flutter_lints` 6 (`lints` 6.x `recommended` plus the Flutter rules), included from `analysis_options.yaml` (why: #16). Fix findings in code; never add `// ignore:` lines or disable a rule without a tech plan.

- `analysis_options.yaml` enables the strict analyzer modes and a rule list grouped by the standard each rule enforces; correctness and future rules are errors, and rules are added or dropped only through a tech plan (why: #22).
- Code under `lib/` is always imported as `package:scaredy_cat/...`, so layer checks match one form (why: #22).
- The app is named ScaredyCat in anything people see (from lib/ui/app_name.dart in Dart code), scaredy_cat for the Dart package and binary names, and com.nehoraigold.scaredycat for bundle and application IDs; "jump scare" is only a domain term (why: #127).
- A `TODO` is written `// TODO(#N): ...` and the architecture test rejects any other form (why: #22).

| Standard | Enforced by |
|---|---|
| Explicit errors, no silent failures | Strict modes (`strict-casts`, `strict-inference`, `strict-raw-types`); `avoid_dynamic_calls`, `avoid_catches_without_on_clauses`, `only_throw_errors`, plus `empty_catches` and `avoid_print` from `flutter_lints`, all as errors |
| No unhandled futures | `unawaited_futures`, `discarded_futures`, `avoid_void_async`, `cancel_subscriptions`, `close_sinks`, all as errors |
| Immutability by default | `prefer_final_fields`, `prefer_final_locals`, `prefer_final_in_for_each`, `prefer_const_constructors`, `prefer_const_constructors_in_immutables`, `prefer_const_declarations`, `prefer_const_literals_to_create_immutables` |
| Clear names, readable code | `always_declare_return_types`, `type_annotate_public_apis`, `avoid_positional_boolean_parameters`, `use_named_constants`, `unnecessary_lambdas` |
| Consistency (one way to do things) | `always_use_package_imports`, `prefer_single_quotes`, `directives_ordering` |
| Layout | `dart format` |
| Layers, `lib/` folders, file size, one-way imports | `test/architecture_test.dart` |
| No `TODO` without an issue number | `test/architecture_test.dart` |
| No hard-coded design values in widgets | `test/design_token_rules_test.dart` |
| Reduce motion read only through `AppMotion` | `test/design_token_rules_test.dart` |
| `AnimatedSize` built only by `ReducibleAnimatedSize` | `test/design_token_rules_test.dart` |
| No InkWell or ink highlight outside `SilentTapTarget` | `test/ui/components/pressed_state_rules_test.dart` |
| Tests build movies only through `buildMovie` | `test/movie_builder_rules_test.dart` |
| Only `lib/composition_root/` and `lib/ui/settings/` use `SpoilerFreePreference` | `test/architecture/scare_visibility_rules_test.dart` |
| No application class imports a setting's concrete class | `test/architecture/setting_rules_test.dart` |
| **Review only** | SOLID, function size, naming quality, *why*-not-*what* comments, no magic values, thin widgets |

Rules left out on purpose:
- `flutter_style_todos`: it wants `TODO(username): ...`, an owner rather than an issue, so the architecture test checks the format instead.
- `public_member_api_docs`: forces doc comments, against "minimal comments".
- `one_member_abstracts`: flags single-method ports such as `MovieReader`, against interface segregation.
- `prefer_relative_imports`: conflicts with the package-import rule above.
- `always_specify_types`, `require_trailing_commas`, `lines_longer_than_80_chars`: type inference and `dart format` own these, and the rules would fight the formatter.

## Layers

```
lib/
  main.dart              # entry point: runs the app ScaredyCatAppFactory builds from StartupInputs.fromPlatform(binding)
  composition_root/      # builds the object graph (ScaredyCatAppFactory); may import every layer
  domain/                # pure Dart: models, interfaces (ports), business rules. No Flutter, no http. One folder per topic.
  data/                  # implements domain interfaces: HTTP, JSON mapping, storage. One folder per topic.
  application/           # state holders (ChangeNotifier) that orchestrate domain interfaces. One folder per topic.
  ui/
    theme/               # design tokens and ThemeData. Owned by the designer.
    screens/             # one file per screen; a folder only when it has private widgets
    components/          # reusable widgets. One folder per topic or kind of widget.
    navigation/          # tabs (AppDestination), pushed routes (ScreenSlideRoute, MovieRoute, SettingsAreaRoute, AboutRoute) and the frame of a pushed screen (NowPlayingScreenFrame). One folder each for routes, tabs and the bottom bar.
    formatting/          # the words and numbers people see and hear. One folder per topic.
    settings/            # the Settings menu's areas, as data (SettingsArea, SettingsMenu, settingsAreaBuilders)
```

**Dependency rule:** `ui → application → domain ← data`. Nothing imports from `ui`. `domain` imports nothing from the other layers. A violation is a blocking review comment.

test/architecture_test.dart enforces the dependency rule and a 150-line limit on every lib/ file; lib/ holds only domain/, data/, application/, ui/, composition_root/ and main.dart, and only composition_root/ and main.dart may import every layer (why: #18).

lib/domain/, lib/application/ and lib/data/ have one folder per topic, named for what it holds (such as movies/ or warnings/), never shared/ or utils/; a topic has the same folder name in every layer that has it, and a port sits in the same topic as its implementation in lib/data/ (why: #457, #458).

lib/ui/components/, lib/ui/navigation/ and lib/ui/formatting/ hold only subfolders, never shared/ or utils/: a file about one part of the app goes in that topic's folder, named as in the other layers (such as movies/), with the timer's ring and readouts in timer/ rather than playback/; a file any part can use goes in a folder named for its kind (such as cards/) (why: #455).

A lib/ folder that directly holds more than about 20 Dart files is a cue for the architect to consider reorganizing it, not a hard limit (why: #457).

Screens below the shell open as routes pushed on the root `Navigator`, never by swapping widgets in place, and bottom-navigation tabs are a list of `AppDestination`s, never a `switch` (why: #20).
Screens are pushed only as ScreenSlideRoute, never MaterialPageRoute: it owns the push transition, its reduce-motion durations and the iOS edge swipe (EdgeSwipeBack) (why: #229). Only a timer restored at launch cuts in (cutsIn) (why: #402).
Every bottom-navigation tab stays mounted in SwipeableTabPages, Offstage and with tickers off while fully off screen, so switching never loses a tab's state; only TabSlideController moves the tab position: a tab tap slides it over (only the search button cuts), a horizontal swipe moves it with the finger and settles by TabSwipeRelease; a tab is built lazily only if its own plan needs it (why: #67, #228, #375, #424).

Past either end of the tabs only the pages move, by TabEdgePull and through TabSlideController.pagesPosition; the pill and the tabs' selected look read TabSlideController.position, which never leaves the tabs (why: #545).

State holders in `application/` are `ChangeNotifier`s exposed with `provider`, and get their dependencies through constructors (why: #2).

An application class that reads another state holder takes a narrow interface that lives beside it in application/, never the concrete class, and the interface needs to be a Listenable only if the class listens to it; when the concrete class can't implement it, an adapter in lib/composition_root/ does (why: #338, #575).

No application class takes a setting (a StoredChoice) as its concrete class: one that reads it takes a ValueListenable of its value, one that must wait for the saved choice also takes the Future from its load(), and one that saves it takes an interface with only that method (why: #573).

Widgets in lib/ui/components/ take data and callbacks through their constructors and never read providers; only screens, NowPlayingSlot, MovieSearchDock, MovieSearchButton, ReduceMotionOverride, and the setting rows, area summaries and save error card in lib/ui/settings/ read state holders (why: #51, #70, #71, #200, #225, #247, #547).

Settings is a menu of SettingsAreas built once at startup by SettingsMenu.of from settingsAreaBuilders and the SettingsPlatform, and each area opens the shared SettingsAreaScreen; an area or setting never changes the menu or that screen, values persist only through the PreferenceStore built in ScaredyCatAppFactory, a failed read means the default, except for a switch that sends data from the phone, where it means off (StoredChoice's choiceWhenUnknown), and a failed write reverts the value and is reported only through SettingsSaveStatus (why: #71, #247, #543).

A Settings area leaves out a background-warning row through SettingsPlatform.warningDestination, never by checking the platform (why: #356).

A setting's state holder extends StoredChoice with its PreferenceFormat, the one implementation of the save contract and its load and save races; its provider is built only with SettingProvider, which starts its load (why: #250, #72, #494).

A StoredChoice whose save through choose fails goes back to what storage is known to hold, never to an earlier unsaved choice; while that isn't known it uses choiceWhenUnknown, which is "never chosen" unless the setting passes another value, and a switch that sends data from the phone and is on by default passes off (why: #557).

A setting's "follow the default" option (such as Auto) is stored as no value, through StoredChoice.choose(value: null) and PreferenceStore.remove, never as a third stored value, so earlier choices load unchanged (why: #305).

A saved choice that isn't a setting (Not now on the warning test offer, each skip arrow's number) is saved through StoredChoice.keep: when saving fails it still applies until the app closes, and nothing is reported (why: #403).

What a screen may reveal about jump scares comes only from ScareVisibility, one value per screen with a flag for each thing it can hide; spoiler-free on and off are its two presets, it is the spoiler-free one unless the saved choice is off, so a missing, unread or unreadable choice never shows a spoiler, and only lib/composition_root/ and lib/ui/settings/ use SpoilerFreePreference, so no screen or component checks the mode (why: #422, #523).

A movie's content labels are optional and about the whole movie: the decoder skips categories the app doesn't know, an empty set means unlabeled, and nothing in the app says or implies that a movie lacks something (why: #394).

A movie's genres, age rating and cut are optional: Movie keeps them as sent, lib/ui/formatting/ words them, an unknown one shows nothing, and the app never assumes a cut (why: #407).

A movie's description is optional and comes only from the backend, never from assets/movies.json; it's a spoiler-free premise shown as sent, only on the idle Movie page, and an unknown one shows nothing (why: #365).

A Settings row is a SettingsRow inside its section's DividedCard, the whole row is its only tap target, and an on/off setting draws SettingsSwitch, never Material's Switch (why: #203); a setting with more than two choices is a SettingsSelectorRow, whose ChoiceSelector options are its only tap targets (why: #305); a read-only row is a SettingsInfoRow and has no tap target (why: #373).

The now-playing bar appears only through NowPlayingSlot, which AppShell shows above the navigation bar, and NowPlayingScreenFrame shows at the bottom of every pushed screen with no tab bar (another movie's Movie screen, every Settings area screen and About); the playing movie's screen, the warning test screen and the walkthrough never show it (why: #70, #164, #247, #248, #298, #356, #547).

A pushed screen whose buttons float over its scrolling content is built on DockedActionsFrame and has no now-playing bar (why: #547).

Movie search state lives only in MovieSearch; while it is open MovieSearchDock replaces AppShell's whole bottom bar, now-playing included, Back closes it, and closing clears the query (why: #200).

What the Movies tab lists, and the sorts and decades it offers, come only from MovieResults, computed from the list, the search, MovieSortFilter and ScareVisibility; the UI shows its applied choice, never MovieSortFilter's own, so a sort that spoiler-free hides can't show, and a new sort is a new MovieSort value with its comparator (why: #364).

AppShell has one dockAction, shown beside the tab bar on every tab, and gives it a HomeTab (the first destination) to select; the search button selects Movies in the same frame as it opens search, and closing search never restores the earlier tab (why: #216).

Tab screens and pushed screens with no tab bar scroll behind a floating bottom bar placed by FloatingBottomBar under BottomFade (Scaffold.extendBody): no bottom SafeArea, but the scroll view ends with scrollEndClearance(context) of padding; every screen in NowPlayingScreenFrame gets the scroll-aware fade (ScrollAwareBottomFade), so it never covers the end of the content (why: #200, #201, #294, #302, #537).

Content that expands inside a scroll view under the floating bottom bar scrolls itself into view once fully open through revealInScrollView, which keeps it clear of the same scrollEndClearance the scroll view ends with; the Movie page's section cards (ExpandableSectionCard) are the exception and never scroll the page (why: #328, #422, #365).

Opening a movie's screen never changes playback: only Watch Movie (SessionStart.watch, which selects and starts in one step) and SessionRestorer select a movie, Watch Movie asks first through SwitchMovieSheet while another movie plays or is paused, and a Movie screen's layout comes only from SessionOwnership (why: #164, #402, #524).

Starting a movie never goes through a screen, sheet or prompt, except SwitchMovieSheet: what the viewer should know first is a card on the Movie page, in MovieWarningCards (why: #524).

Every bottom sheet is built on SheetShell, which alone pushes SheetRoute and closes a sheet only once (why: #394).

A session ends only through MovieSelection.clear(), which PlaybackController follows by resetting: End movie (after EndMovieSheet) and Back to movies call it through SessionExit after the route's exit transition, and SessionAutoEnd calls it SessionAutoEnd.delay after playback finishes (why: #191).

The running session is saved only by SessionKeeper, through LatestSessionSave and the SavedSessionStore port, and only when a restore would bring back something different; it is removed when the session ends or finishes or another movie is chosen, never at launch or on dispose, and a failed save reports nothing. Whether a playing movie was moved comes only from MovieStart (why: #420).

A saved session is resolved once per launch, only by SessionRestorer, after the movie list, the lead time and the scare filter have loaded; until then nothing cancels a playing session's pending warnings and the Movies tab keeps its loading view. It restores playback before it selects the movie, so the saved session is never removed on the way (why: #402).

Section headings are sentence case through SectionHeading, and nothing in lib/ upper-cases text, because screen readers may spell capitals out; the only exceptions are RatingLabel, whose codes are meant to be spelled out, and GenreNames, which capitalizes first letters only (why: #115, #199, #399, #407).

Full-screen loading, error and empty states are built with StatusView, and movie-load failure copy lives only in MovieLoadFailureMessage (why: #107).

A list whose length comes from movie data is built lazily with slivers (DividedSliverCard), never as a Column of every row; one movie's scares are the exception, a few dozen rows inside one expanding card (why: #326, #422).

The logo is drawn only by ScaredyCatLogo, the only file that imports flutter_svg, from the bundled assets/logo/ SVG that LogoExpression names, and it is always decorative; app icons are generated from tool/app_icon/ with flutter_launcher_icons and never edited by hand (why: #159).

The launch splash is native only, generated from tool/splash/ with flutter_native_splash (never a runtime dependency, never edited by hand), and its colour is checked against AppColors.background by a test (why: #374).

main() only creates ScaredyCatBinding, loads the date formats and runs ScaredyCatAppFactory.create(StartupInputs.fromPlatform(binding)): the platform, the --dart-define values and the resources tests can't use for real reach the object graph only through StartupInputs, so tests build the same app main() runs (why: #358, #555).

The composition root injects a factory for each collaborator a state holder owns and disposes, so a remounted provider never receives a disposed instance (why: #18).

ScaredyCatApp takes its platform ports in immutable groups, one per topic, that only lib/composition_root/ uses: a provider group takes a whole group only when it uses every member, and state holders take single ports (why: #494).

Platform side effects (time, haptics, network, storage) always sit behind a domain interface, so tests can substitute fakes.

Movie payloads are decoded only through the MovieListDecoder injected into each reader; the app runs BackgroundMovieListDecoder, so decoding never blocks the UI thread on phones (why: #326).

Background jump scare warnings go only through BackgroundWarningScheduler, which receives times and never scare data, and are pending only while the app is not in use (AppUse, which the app switcher and system prompts end) and playing, or until SessionRestorer takes them back at launch; closing the app never cancels them; each scare has one warner: BackgroundWarnings leaves the scares whose notification is really pending to notifications through leaveToNotifications, takes back the unfired ones on return, and the app warns about every other scare; only LocalNotificationBackgroundWarnings and LocalNotificationWarningTest use the notification plugin, through one shared NotificationPluginQueue, and the warning test has its own notification id that movie warnings never cancel (why: #141, #355, #402, #419).

Where background warnings can arrive comes only from WarningRouting.destination, built once in the composition root; other code reads the injected WarningDestination and never checks the platform for it (why: #355).

The Movie page offers the warning test only through WarningTestOffer.isDue, and Not now is a nudge, not a setting: a failed save hides the offer until the app restarts and reports nothing (why: #188).

Which jump scares warn is decided only by ScareFilter, through PlaybackController.warningSchedule; the countdown, in-app and background warnings all read that schedule, never the movie's full one (why: #249).

The screen is kept on only through the ScreenWakeLock port, held by ScreenWakeKeeper exactly while Keep screen on is on, the app is visible and playback is playing; only WakelockPlusScreenWakeLock imports wakelock_plus (why: #250).

Taps never play a system sound: `AppTheme` turns off `enableFeedback` for every button, list tile and tooltip, widgets whose default overrides the theme set it off themselves, and Android's `MainActivity` mutes view sound effects; only play/pause, the skip arrows (a tap or a hold), Watch Movie, the Spoiler-free switch, grabbing the timer dot and dragging it to a stop confirm a tap, through `TapFeedback`, which is lighter than `JumpScareAlert` (why: #111, #122, #422, #448).

The iOS background warning plays the bundled all-silent ios/Runner/silence.wav, never the default sound, because a soundless iOS notification doesn't vibrate; a test keeps the file silent and in the Runner bundle (why: #352).

Every jump scare vibration goes through the HapticDevice port, which alone knows the pattern and which platforms can't vibrate (why: #110, #188).

Jump scare order is known only to JumpScareSchedule; UI lists scares through JumpScareSchedule.inTimeOrder, never in payload order (why: #23).

Elapsed playback time comes from a monotonic clock behind PlaybackClock, plus wall-clock time the device slept or the app was suspended while running. Ticks only trigger re-evaluation, and ScareWarnings warns once for the scares crossed since its last check, but never for one more than DueJumpScare.lateLimit in the past (why: #5, #69).

A warning skipped for being late is reported only through SkippedWarningCheck, which decides when that was unexpected and passes on no scare data (why: #544).

A jump scare warns WarningLeadTime before it: only ScareWarnings holds WarnedScares, reads the lead at each check and calls JumpScareAlert, while PlaybackController only decides when to check, so a warned scare never warns again, a scare whose lead window has started warns at once, DueJumpScare.lateLimit counts from the scare, and the countdown still runs to the scare (why: #72, #331).

Playback moves only through PlaybackMoves: adjustBy, clamped by PlaybackRange to 0..MovieEnd.timelineEnd (the movie's end when known, otherwise the last jump scare), and letting go of a hold. A move onto MovieEnd.time finishes the movie. A move also moves WarnedScares: forward to the new position, warning at once for unwarned scares within the lead after it, or back to the new position plus the lead but never before the new position, so scares at or before it never alert and scares after it alert once when reached (why: #109, #251, #72, #448).

While playback is held (HoldablePlayback, only by PlaybackDragController) its clock runs on and nothing warns, finishes, starts, pauses or adjusts it; the hold lives in PlaybackSession and ends when the app is no longer in use, so it can't silence warnings for good (why: #448).

The timer's dot is dragged only through TimerDotDrag, which cancels the hold when its gesture is interrupted or it's removed; while held, the timer shows only PlaybackReadout.readingWhile under TimerVisibility.whileHeld, and TimerHoldGuard ignores every other touch and Back (why: #404).

The time to the next jump scare and whether it is imminent come only from `ScareCountdown`, and timer progress only from `ProgressSpan`, which runs to `MovieEnd.timelineEnd`; widgets never subtract scare times or compare against the threshold (why: #105, #132).

The timer's phase comes only from PlaybackPhase.of and its label only from PlaybackPhaseLabel, so the countdown hero and the now-playing bar always agree (why: #70).

Glass and its shadow are drawn only by GlassSurface: a grouped backdrop blur then saturation, or a solid fill when MediaQuery.highContrastOf is set; glass tints are the mockups' exact opacities, the text on them is checked by test against the brightest blurred content a tab can put behind them; every other shadow and top-edge highlight comes from a SurfaceDepth in the look's AppElevation drawn by RaisedSurface, and ColorScheme.shadow stays transparent (why: #70, #200, #201).

A tappable GlassSurface adds no semantics of its own: its caller wraps it in a labeled Semantics with the same onTap (why: #282).

A control that closes when anything outside it is used is wrapped in OutsideUseRegion, not a full-screen barrier: a touch outside does nothing else, and a screen reader's action also acts, because Flutter can't consume it; a control that must still act on that touch joins the region's groupId through a TapRegion (why: #312, #514).

Widgets learn about reduce motion only from AppMotion.duration and AppMotion.isReduced, which count either MediaQuery.disableAnimationsOf (Android) or MediaQuery.reduceMotionOf (iOS) and are the only readers of both (checked by test/design_token_rules_test.dart), so an in-app setting overrides them once at the root by setting both flags (why: #227).

Only ReducibleAnimatedSize builds an AnimatedSize, because AnimatedSize asserts with a zero duration and reduce motion must skip it (why: #243).

The in-app Reduce motion choice lives only in ReduceMotionPreference (null means Auto: follow the phone) and reaches widgets only through ReduceMotionOverride in MaterialApp.builder, which always wraps the app in one MediaQuery, either setting both flags to the choice or passing the platform's values through, so a change never remounts the Navigator (why: #225).

While the phone removes animations, Flutter cuts every animation to a twentieth of its length; only AnimationLimitBinding stops that, app-wide, and AnimationLimitKeeper does so exactly while the Reduce motion choice is Off, so no AnimationController sets its own animationBehavior (why: #555).

A selection pill (SlidingPill) moves under the reduce-motion value in force after its selection changed, so a choice that changes reduce motion moves the pill under the setting being chosen (why: #305).

Content that fades and rises in uses FadeRiseTransition, and a state swap that only fades uses FadeSwitcher; a leaving child only fades, takes no taps and leaves semantics at once (why: #227, #229).

Pressed states are drawn by PressedFill (through SilentTapTarget or PressedButtonStyle), never by InkWell's highlight or a button's pressed overlay, whose fade is fixed at 200 ms and ignores reduce motion; only SilentTapTarget builds an InkWell (why: #220, #283).

The card look comes only from AppCard, and a list is one DividedCard with hairline dividers, never a card per row (why: #201). Summary and Jump scares on the Movie page are each one ExpandableSectionCard, an AppCard whose ExpandableCardRow opens the section's body (why: #422, #365).
A lazy list is one DividedSliverCard instead, the only other place that draws the card look: a lazy sliver can't sit inside RaisedSurface, so it paints AppCard.gradientOf, AppCard.borderRadius and AppCard.depthOf on a DecoratedSliver, with TopEdgeHighlightPainter on its first row (why: #326).
An expandable card row is built only with ExpandableCardRow, which alone owns the toggle, its reduce-motion timing, the reveal into view and the row's one expanded-state node (why: #356).

Movie, the timer, Settings area screens and About start with ScreenHeader, the only back button, which pops with Navigator.maybePop (why: #201, #247, #248). Only the timer replaces that through ScreenHeader.onBack, with Navigator.pop, so "<" leaves in one tap while system Back first closes an open menu or step picker (why: #312, #403).

The walkthrough is the one pushed screen without ScreenHeader: its WalkthroughHeader has no title, and its Back, like system Back, goes to the previous step; every step change goes through WalkthroughProgress.show (why: #547).

Redesigned widgets draw icons only as AppGlyph paths copied from the mockups, never Material icons, and the bottom bars are our own widgets (GlassTabBar, GlassTab), never Material's NavigationBar (why: #200, #201).

The selected-tab pill is one CellPill behind GlassTabBar's tabs, and it and the tabs' selected look read the same tab position TabSlideController owns, so pill and page agree everywhere but past the ends; never drawn by each GlassTab (why: #228, #375, #424).

Whether a movie is over comes only from `MovieEnd`: its optional runtime, never earlier than the last jump scare, and a movie with no runtime never finishes on its own (why: #106).

## System

The app is a client only. Movie data comes from `assets/movies.json`, bundled with the app, or from a separate backend when the build sets `BACKEND_URL` (why: #37). Everything that touches the platform (network, assets, storage, time, haptics, notifications) sits behind a domain interface.

```mermaid
flowchart LR
    viewer([Viewer in a dark theater])
    subgraph device[Phone or browser]
        app[ScaredyCat<br/>Flutter app]
        bundled[(assets/movies.json<br/>bundled in the app)]
        haptics[[Vibration motor]]
        notifications[[OS notifications]]
        saved[(Last good movie list<br/>app support file, or browser storage on web)]
    end
    backend[(Movie backend<br/>separate repo)]
    config{{"BACKEND_URL (optional)<br/>--dart-define at build time"}}

    viewer -- picks a movie, starts the timer --> app
    app -- reads when BACKEND_URL is unset --> bundled
    app -- GET /v1/movies over HTTPS --> backend
    backend -- JSON: movies and jump scare times --> app
    app -- POST /v1/diagnostics: crash reports, unless turned off; usage data, if turned on --> backend
    app -- saves each good download, shows it at launch --> saved
    app -- vibrates at each jump scare --> haptics
    app -- schedules warnings while not in use and playing --> notifications
    haptics -. feels it .-> viewer
    notifications -. buzzes with the screen locked .-> viewer
    config -. configures .-> app
```

Movie data source is chosen at build time in the composition root: a blank `BACKEND_URL` reads the bundled `assets/movies.json`, and a set but invalid value fails fast instead of falling back to bundled data (why: #37).

`assets/movies.json` is edited only through `tool/draft_movie.dart` and `tool/add_movie.dart`, which check it with the app's own decoder and keep it sorted by title. Facts (title, director, year, runtime, scare times and types) may come from wheresthejump.com, but its descriptions are copyrighted, so the app ships its own (why: #155).

The backend seed file is written only by `tool/export_movies.dart` into the gitignored `movie_export/`: facts only and never descriptions, every film checked with the app's decoder and given a `tmdb-<id>` from a clear TMDB match or from `tool/movie_data/tmdb_choices.json` (the owner's choice always wins), and the TMDB token read only from `TMDB_API_KEY` and sent only in a header (why: #268).

Movie data, bundled or from the backend, is an object whose "movies" key (defined only in MovieJsonDecoder.listKey) holds the films; every film has a required, opaque string id (tmdb-<TMDB id>, or sample-<slug> for bundled samples) that the app compares but never parses (why: #279).

The backend URL is build-time configuration (--dart-define=BACKEND_URL) holding only the backend's address, checked by BackendUri.parse at startup: HTTPS only, absolute, with a host, no query or fragment, and no version path segment. A set but invalid value fails fast (why: #4, #292).

Each version of a backend endpoint has one home in lib/data/ (MovieApiV1, DiagnosticsApiV1) and nothing outside lib/data/ names it; within a version only optional fields are added, the decoder ignores unknown keys, and a saved movie list keeps the version that wrote it and is read only through that version's decoder (why: #292, #543).

A crash report holds only an error's type or a crash's signal, the library and action names written in code, stack frames, the platform and the build, chosen only by ErrorReportBuilder, NativeCrashReportBuilder and DiagnosticReportCodec: never an error's message or context, an ID or a time. It waits in a ReportQueue, which holds only what its switch allows, and ReportDelivery sends it only while no movie plays; a failure to save or send one is never reported (why: #543, #544).

Crashes of an earlier run come only through NativeCrashSource, which is read at every launch even while Crash reports is off, and CrashCutoff drops any from before it was last turned on; a close by the system or the viewer is never a crash (why: #544).

A usage event says only that the timer was started, paused, adjusted or finished, or which setting was changed and saved, never its value, the movie or a time; it's built only by UsageReportBuilder, recorded only by UsageRecorder while Usage data is on, and waits in its own UsageQueue with its own ReportDelivery, so neither switch affects the other's reports. A new setting is added to SettingsUsage in UsageDataProviders (why: #536).

In backend builds the movie list on screen changes only through MovieListController.load (launch, Try again), refresh (pull to refresh, Update movie list) and showLatest (reopen, via MovieListReopenRefresh); a download is saved, through MoviePayloadStore, only by StoredMovieDownloadCache after it decodes, an automatic download is held until the next reopen, a failed download reaches the user only as one MovieRefreshNotice through RefreshFailureReporter, shown once by the Movies tab, and the bundled list is never a fallback (why: #327, #266).

The movie list GET is conditional only through HttpMovieReader: it sends the saved payload's ETag (stored only after EntityTag.parse accepts it) as If-None-Match, and a 304 counts as a good download that keeps the saved bytes and ETag and re-dates the saved list (why: #293).

Build info is build-time configuration parsed only by BuildInfoDefines into one BuildInfo provided at the root: the version only from pubspec.yaml via Flutter's appBuildName/appBuildNumber (never --build-name, --build-number or a define of our own), the commit and time from GIT_COMMIT and BUILD_TIME; an unset or invalid value shows as unknown and never fails startup, and only BuildInfoLines words it (why: #204, #367).

Build mode is build-time configuration parsed only by BuildModeDefine: BUILD_MODE=dev is a dev build, blank is release, and any other value fails fast; it reaches the UI only through SettingsPlatform.buildMode, dev-only UI and behavior exist only in dev builds, and a release build's Settings never changes (why: #373).

### Target layers

```mermaid
flowchart TB
    main[main.dart and composition_root/<br/>composition root]
    subgraph ui[ui]
        screens[screens/]
        components[components/]
        theme[theme/]
    end
    application[application<br/>ChangeNotifier state holders]
    domain[domain<br/>models, ports, rules<br/>pure Dart]
    data[data<br/>HTTP, JSON, timers, haptics]

    ui --> application
    ui --> domain
    application --> domain
    data -- implements ports --> domain
    main -. builds and injects .-> ui
    main -. builds and injects .-> application
    main -. builds and injects .-> data
```

## Toolchain

Flutter is pinned to one exact version in `.github/actions/setup-flutter/action.yml`, which every workflow uses. CI runs `flutter pub get --enforce-lockfile`, and bumps follow "Toolchain" in `docs/TESTING.md` (why: #13).

The review-round cap and the failed-run retries stay inline in agent-pipeline.yml, because agents can change any script a workflow checks out but not a workflow file; test/tooling/workflow_scripts/ runs them from the YAML against a fake gh, never a copy (why: #401).

Android build tooling (Gradle, AGP, Kotlin, the Java target) follows the pinned Flutter's app template, each version set in one Gradle file, and moves with every Flutter bump (why: #151).

The iOS deployment target follows the pinned Flutter's app template, set in project.pbxproj, and moves with every Flutter bump; ios-build.yml must build the app on macOS whenever native iOS inputs change (why: #152).

iOS plugins come through Swift Package Manager only; CocoaPods comes back only in a PR that names the plugin needing it and restores a Podfile deployment-target check (why: #176).

The iOS app uses the pinned Flutter template's UIScene lifecycle (SceneDelegate, the Info.plist scene manifest, plugins registered in didInitializeImplicitFlutterEngine), and moves with every Flutter bump (why: #177).

CI fails when line coverage of all of `lib/` falls below the ratcheting gate in `tool/coverage/coverage_config.dart`. Every `lib/` file counts, untested ones as 0% through the generated coverage imports, and only generated code may be excluded (why: #17).

Shared docs and tests never list every file, class, component, screen or token: tests scan folders, coverage imports are generated (`test/generated/`, gitignored) and checked by `tool/check_coverage.dart`, and docs hold purpose and rules while values stay in code (why: #126).

A test never checks only that something a finished change removed is still gone, unless a tool can bring it back, and never lists which files have adopted a shared component; the PR that makes the change shows it instead (why: #495).

A test never checks a doc's wording, only a value the doc shares with code, config or another file, or how the docs are organized; the PR's reviewers check that a new rule is recorded (why: #500).

Tests build a Movie only through buildMovie in test/fakes/movie_builder.dart, passing just the fields they're about, so a new Movie field changes one test file; test/movie_builder_rules_test.dart rejects any other Movie(...) call under test/ (why: #291).

Tests build ScaredyCatApp only through buildApp or, to watch or drive its fakes, AppHarness, and port groups only through FakePorts, so a new port changes one file of fakes (why: #494).

Motion previews are recorded only through testMotion, and package:image is a dev dependency imported only under test/ui/golden/motion/, never in lib/ (why: #574).

The `pubspec.yaml` SDK lower bounds (Dart `^3.13.0`, Flutter `>=3.47.0`) match the oldest SDK the dependency graph needs, and they rise only in a dedicated PR because the language version drives formatting and lints (why: #11).

UI code and widget tests import package:material_ui/material_ui.dart, never package:flutter/material.dart. domain/ imports no Flutter, application/ at most package:flutter/foundation.dart, and data/ adapters only the Flutter library they wrap (services, widgets binding), never material_ui (why: #9, #141).
