# Design

Owner: **designer**. *Draft written from the existing code. The designer turns it into a full design system.*

**A redesign is approved but not built yet:** [Moonlit glass](design/redesign/README.md). This file describes the app as it is today. A PR that builds part of the redesign updates this file for that part.

## Context drives everything

The app is used **in a dark movie theater, mid-movie, often while scared**. That means:
- **Dark theme by default.** Bright screens annoy other viewers and ruin the user's night vision.
- **Glanceable.** The essentials (time to the next scare, play/pause) are readable in under a second.
- **Large touch targets:** at least 48×48 dp, operable by feel.
- **Silent.** Haptics only, never sound: no tap or long-press anywhere plays a system sound. The one exception is the iOS background warning, whose default sound is how iOS vibrates (see Ready).
- **No spoilers.** Scare descriptions stay collapsed until the user asks.
- **The app keeps its current name**, and its logo is the ScaredyCat cat (see Logo).

## Logo

The artwork lives in `docs/design/logo/`: six expressions, each in three versions. The app bundles only the **no-fur** version (`scaredycat_<expression>.svg`), because every screen is dark. Its face is see-through, so it only sits on `background` (near-black), never on a card, a light fill or a gradient.
- **Expressions in the app:** normal (the Movies header and About), peeking (Movies loading), confused (Movies empty: no search match or an empty list), frustrated (Movies error and offline). Peeking right and exasperated stay unused. Movie, Ready and the timer show no logo, so the timer stays glanceable.
- **`ScaredyCatLogo`** is the only component that draws it, from a `LogoExpression` and an `AppSizes` size: `logoMark` beside the name, `logoHero` in status views and About. The sizes never scale with text.
- **Always decorative:** hidden from screen readers, because the text beside it says everything. An error is never shown by the cat alone.
- **Dark theater:** static, never animated or glowing, no shadow, never on a light fill.
- **App icon:** the no-fur normal cat, as large as each platform's icon mask allows without clipping it, on a solid `background` fill on Android (adaptive: a `background` layer, cat inside the central 66%), iOS (flat square, no transparency, no baked-in corners) and web (cat inside the maskable safe circle: favicon, icons, and the manifest's background and theme colors). The icons are generated from `tool/app_icon/` and never edited by hand.

## Tokens

All design values live in code under `lib/ui/theme/`. Widgets must read them from `Theme.of(context)` or the token classes and never hard-code colors, sizes or fonts. This doc gives each token class's purpose and rules, never its values or a list of every token: the code under `lib/ui/theme/` is the only home of the values.

**Look:** dark, cinematic and calm: a premium utility, not a horror game. Near-black background (OLED-friendly), one purple accent for brand and primary actions, and red only for a real warning. Nothing glows, pulses or flashes. Dark only, no light theme. The countdown to the next scare is the main visual while watching. The direction comes from `docs/design/inspiration/DESIGN_DIRECTION.md`, adopted where this file says so and never copied.

| Token class | Purpose |
|---|---|
| `AppSpacing` | The spacing scale (`xs` up to `xl`) and the layout roles built on it: `screenEdge` on each side of a screen, `stackGap` between blocks, and `floatingBarGap` above and below a floating bar. |
| `AppRadius` | Corner radii by kind of surface: `card` for cards, panels and fields, `button` for buttons. |
| `AppSizes` | Fixed sizes of components, such as minimum tap targets, icons, bars and the logo (`logoMark`, `logoHero`), named for what they size and shared where components match. A tap target never drops below 48 dp, and a minimum height grows with large text instead of clipping. |
| `AppColors` | The raw palette, plus the shadow color. Only `AppColorScheme` and `AppElevation` read it. |
| `AppColorScheme` | The dark `ColorScheme`, built role by role from `AppColors` and never seeded. Widgets read colors only through it. It has no surface tint, and its `shadow` stays transparent so Material widgets never cast default shadows. |
| `AppElevation` | The one shadow, `floatingShadow`, used only by `FloatingSurface`. Black, because a lighter shadow would glow on the dark background. |
| `AppTypography` | The text styles: the theme's headings `display`, `headline` and `title` (`displaySmall`, `headlineSmall`, `titleLarge`), running text `body` (`bodyLarge`), the timer hero's `countdown` (tabular figures; the hero picks its color), the now-playing bar's `countdownCompact` (`title` size with tabular figures), and `AppTypography.muted` (body) and `AppTypography.label` (small headings, upper-cased by the widget), both in the muted text color. |
| `AppMotion` | The one animation, a short fade. Widgets use `Duration.zero` when the platform asks for reduced motion. |

**Colors:** a near-black `background`, two surface steps above it (`surface` for cards, panels and the bottom bar, `surfaceHigh` for the search field, secondary controls and pressed states), an `outline` for card borders and dividers, two text colors (`textPrimary` for body, `textMuted` for meta text), one purple `accent` for primary buttons, the selected state, icons and progress, and `error`, the warning color, used only for a real warning: an imminent scare, the major scare icon, errors. These are palette (`AppColors`) names. Widgets get them through `AppColorScheme`, where role names differ: `ColorScheme.surface` is `background`, and cards use `surfaceContainer`.

`accent` works as a text color, a component border and a fill: it reaches 4.5:1 on `background`, `surface` and `surfaceHigh`. Text and icons on an accent fill are `onAccent` (near-black), never white (white on `accent` is under 3:1). Text pairs reach 4.5:1, checked by `test/ui/theme/theme_contrast_test.dart`.

Severity and state are never color alone: they always come with a label or an icon. `caution` and `success` from the inspiration are not adopted until a feature needs them.

- **Type:** the `AppTypography` styles only. `label` is always upper case, and `countdown` uses tabular figures. The system font everywhere; the app bundles no fonts.
- **Spacing and radius:** `AppSpacing` and `AppRadius` only. **Elevation:** none; use surface steps and `outline` borders, not shadows. The one exception is a surface that floats above scrolling content (`NowPlayingBar`), which uses `FloatingSurface` and its `AppElevation.floatingShadow`. Cards and the navigation bar stay flat.
- **Motion:** `AppMotion` fades only, honoring reduce-motion; no pulsing countdown. **Haptics:** at each scare, plus a light tap on play/pause and the adjust-time buttons (no sound anywhere except the iOS background warning; Start has no haptic).
- **Icons:** bundled Material rounded/outlined icons only, one per jump scare type, `warning_amber` as the fallback.

## Screens

| Screen | Purpose | States to design |
|---|---|---|
| Movies | Search and pick a movie | loading, error/offline, empty search, list |
| Movie | Scare summary, scare list and Watch | idle, playing, paused, finished |
| Ready | Start the timer when the movie itself begins, and test vibration first | not tested, vibration sent, not felt, unavailable; background warnings not asked, on, off |
| Settings | Adjust how the app behaves; each change saves at once | empty, sections, save error |
| About | App info | — |

**Layouts (target):** every screen has `screenEdge` on each side and `stackGap` between blocks, with `AppHeader` or a back row on top.
- **Movies:** `AppHeader` (the normal cat at `logoMark`, an `sm` gap, then the app name in mixed case with `Cat` in `accent`, on one line, scaled down rather than broken mid-word at large text), a search field (`surfaceHigh`, `card` radius, at least `searchFieldHeight` high), a `label` section heading, then one `MovieCard` per movie: `surface` with an `outline` border and `card` radius, title in `title`, year and scare count in `textMuted`, a chevron. The whole card is the tap target. No posters until #73.
- **Movie:** back row with the title (`headline`), then `MovieDetails` when the movie has any: up to two centered `textMuted` lines with no gap between them, year and runtime ("1963 · 1 h 52 min") then "Directed by …". A missing detail (blank text, or a runtime under 1 minute) is left out, and a movie with none has no block and no gap. Screen readers hear each line once, with a comma for the dot. Idle only, never on Ready or the timer. Then a `ScareSummary` row of three equal stat tiles (total, major, minor, derived from the scares), the `PrimaryActionButton` "Watch Movie" with a one-line hint under it, then the scare list. A scare tile shows an icon, the timestamp (`title`), the type and a chevron; the description stays collapsed until tapped.
- **Ready** (opened by Watch Movie, before the timer): back button, the movie title (`headline`, wraps), the instruction in `body` ("Press Start when the movie itself begins, after the trailers and ads."), a `HapticStatusCard`, a `NotificationStatusCard`, a full-width `SecondaryActionButton` "Test vibration", and the `PrimaryActionButton` "Start" pinned at the bottom while the rest scrolls. Start is always enabled, even when vibration is unavailable or background warnings are off. No scares, times or descriptions (no spoilers).
  - `StatusCard`: the shared chrome of both status cards: `surfaceContainer` fill, `card` radius, `md` padding, a `statusCardIcon` icon and `body` text, with an optional action below. Every state has an icon and words; warnings use `error` for both, so color is never the only signal. It's a live region, and the state swap is an `AppMotion` fade (instant with reduce-motion).
  - `HapticStatusCard`: a `StatusCard` whose warnings are unavailable and not felt. After a test it asks "I felt it" / "I didn't", because Flutter can't detect vibration turned off in settings.
  - `NotificationStatusCard`: a `StatusCard` for background warnings (#141). Not asked shows a full-width `SecondaryActionButton` "Turn on background warnings", the only way the OS permission prompt appears. Allowed has no action. Denied is the warning, and it is also the one-time notice: no snackbar or dialog. The card stays hidden while the permission is read, and on the web and desktop, which have no background warnings. Each Ready visit reads the permission again.
  - The background warning itself is drawn by the OS: the title "Jump scare coming up", no body, never the scare's type, time or description, the same text on the lock screen, and no badge. On Android it uses the "Jump scare warnings" channel ("Quiet buzz at each jump scare"), with vibration and no lights. Background jump-scare notifications: Android is silent with vibration. iOS plays the default notification sound, because a silent iOS notification doesn't vibrate. In silent mode iOS turns that sound into a vibration. The app plays no custom sounds. So the iOS permission prompt asks for alerts and sound. In the foreground the app vibrates as usual and shows no notification, and a scare that passed while the app was hidden never buzzes on return.
  - `SecondaryActionButton`: the outlined twin of `PrimaryActionButton`, with the same minimum height and radius, an `outline` border and a `textPrimary` label (never `accent` text on `background`). Test vibration is disabled for 1 s after a tap.
- **Timer (playing, paused, finished):** the hero is the time to the next scare, with a `label` above it ("Next warning in", "Paused", "The movie is over"), a fully rounded progress bar through the movie, elapsed time, and the round `PlaybackControl` at the bottom, within thumb reach. `AdjustTimeRow`, an `lg` gap and the control form a fixed bottom block that never scrolls, at any text size. Only the content above it (title, hero, progress) scrolls, and only on a screen too small for it, with at least `md` above the bottom block. On the timer the title keeps at most 2 lines, ellipsized, and from `largeTextScale` text 1 line, with no gap above the hero, so the whole top block fits a 360×640 phone at 2x text. Right above the control, `AdjustTimeRow` holds four `AdjustTimeButton`s (-30 s, -15 s, +15 s, +30 s): `surfaceHigh` fill, `title` label, `primaryActionHeight` high, `button` radius, `sm` gaps, wrapping to two rows of two at large text. Minus buttons are disabled at 0:00 and plus buttons at the last scare (fill `surface`, muted label). They make no sound and give one light haptic per tap (none when disabled), screen readers hear "Back 30 seconds" and so on, and each tap announces "Moved to h:mm:ss". When a scare is under 10 seconds away the countdown turns `error` and the label reads "Jump scare now"; after the last scare the label reads "No more warnings" and the number goes away. The countdown reads `mm:ss` under an hour and `h:mm:ss` above, and scales down rather than clip. The bar runs from 0:00:00 to the movie's runtime when the movie data has one, so it reaches 100% exactly when the finished state starts. A movie with no runtime keeps the bar running to the last jump scare. In both cases the value is clamped to 0-100%. The bar has no scare markers and no total-time label, so it never shows where a scare falls. The scare list is hidden while the timer runs. Screen readers hear the countdown in words ("42 seconds to the next warning"), and only label changes are announced. Finished starts when elapsed time reaches the movie's runtime; a movie with no runtime in its data has no finished state. Finished shows a check icon in `accent` under the label instead of the number, and replaces the whole bottom block (the adjust row and the control) with a "Back to movies" `PrimaryActionButton`, pinned in the same place.
- **Now-playing bar** (`NowPlayingBar`): on every tab, above the navigation bar, and at the bottom of another movie's screen, while a movie is playing, paused or finished; hidden when idle and on the playing movie's own screen. A tap from another movie's screen replaces that screen with the playing movie's, so Back goes to the list. It floats: a `FloatingSurface` card inset by `screenEdge` on each side, with a `floatingBarGap` margin above it and between it and the navigation bar. The bar owns that margin, so a hidden bar leaves no gap. Inside, with `md` horizontal and `xs` vertical padding: the phase label (`label`, the timer's words) over the title (`body`, 1 line, ellipsized), then the value (the time in `countdownCompact`, `error` when imminent; a pause icon; nothing after the last scare; a check in `accent` when finished) and a `textMuted` chevron. The whole card (not its margins) is one tap target, at least `nowPlayingBarHeight` high and growing with text while the margins stay fixed, that opens the movie's timer; pressed is `surfaceHigh`, with no haptic or sound.
  - `FloatingSurface`: the look of a surface that floats above scrolling content: `surfaceContainer` fill, `card` radius, a 1 dp `outline` border all round, `AppElevation.floatingShadow`, and a pressed state clipped to the rounded shape. It knows nothing about what it holds. It appears, disappears and changes label with the `AppMotion` fade, never pulses, and never shows a scare's type, time, description or count. Screen readers get one button ("Now playing: <title>. <label>, <time in words>. Opens the movie.") and hear only label changes, never each second. "Back to movies" on the finished screen ends the session and hides it; system Back keeps it.
- **Browsing mid-movie:** opening another movie never touches the timer. Its screen is the idle Movie layout with the now-playing bar. While a movie plays or is paused, Watch Movie there opens `SwitchMovieSheet` first; once it has finished, or when nothing plays, Watch Movie goes straight to Ready.
  - `SwitchMovieSheet`: a modal bottom sheet, `surfaceContainer` fill, `card` radius on the top corners, no shadow, `screenEdge` padding, safe-area aware, `stackGap` between blocks: the heading "Stop the current movie?" (`title`, a semantic header), the body "Warnings for <playing title> will stop, and this movie will start from 0:00." (`body`, no scare details), then the full-width `PrimaryActionButton` "Keep current movie" and `SecondaryActionButton` "Stop and watch this one". The safe choice has the accent, so a stray tap in the dark doesn't end the timer, and nothing is red because it isn't a warning. A scrim tap ("Dismiss"), a swipe down or Back counts as keep. Switching ends the current session at once and opens Ready for the new movie. No haptic or sound; it appears instantly with reduce-motion, and its content scrolls at large text with the buttons last.
- **Loading, error, empty:** centered, the state's cat at `logoHero` (peeking, frustrated or confused) with `stackGap` below, one line of `title`, one line of `textMuted`, and for errors a "Try again" `PrimaryActionButton`. Loading has no spinner: the peeking cat and "Loading movies..." replace it. The text alone carries the meaning.

**About layout:** the normal cat at `logoHero`, left-aligned, `stackGap`, then the `headline` heading, `body` text, `screenEdge` sides, `xl` top and bottom, `stackGap` between them, safe-area aware.

**Settings layout:** the middle bottom-nav tab (`settings_outlined`, filled `settings` when selected). The same chrome as About (no cat): `screenEdge` sides, `xl` top and bottom, safe-area aware, scrolling as a whole, a `headline` heading "Settings" (a header for screen readers), then `stackGap`, then one `SettingsSectionView` per section with `stackGap` between them. There is no Save button: a change saves at once and survives a restart.
- **Empty** (no sections yet): the heading, then a centered `StatusView` with no cat and no action: "Nothing to adjust yet" / "Settings will appear here as they are added."
- **Loading:** none. A row shows its default until the stored value is read. A failed read keeps the default, with no error.
- **Save error:** a failed save puts the row back and shows a `StatusCard` above the sections (`error_outline_rounded`, "Couldn't save that setting. Try again.", `error` styling), which fades out on the next successful change (instant with reduce-motion). No snackbar or dialog.
- `SettingsSectionView`: a `SectionHeading`, an `sm` gap, then its rows with `sm` gaps.
- `SettingsRow`: the shell of every setting: `surfaceContainer` fill, `outline` border, `card` radius (like `MovieCard`), at least `settingsRowHeight` high and growing with large text, `md` side padding, the title in `title`, optional one-line help text in muted body, and the control on the trailing side. The whole row is the tap target and screen readers hear it as one node: title, help text, then the control's state. Later control kinds reuse this shell.
- `SettingsSwitchRow`: a `SettingsRow` with a `Switch` (`accent` when on). A tap on the row or the switch flips it once. An off switch draws its thumb and track border in `textMuted` (`AppSwitchTheme`), because `outline` is too faint on a card.
- Setting titles and help text stay spoiler-free.

## Accessibility

- Text contrast of at least 4.5:1, even on the dark theme.
- Every icon button has a semantic label.
- Supports system text scaling up to 200% without clipping.

## Visual verification

Every screen and component state has a **golden test**. A UI change is reviewed by comparing the golden images in the PR.
