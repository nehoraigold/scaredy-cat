# Design

Owner: **designer**. *Draft written from the existing code. The designer turns it into a full design system.*

This file describes the app as it is today.

## Files

This file has the rules for every screen. The rest is split up, so that you read only what you need and PRs for different screens don't conflict. **Read this file, [components](design/components.md) and the file of each screen you work on.**

| File | Covers |
|---|---|
| [components](design/components.md) | Surfaces, buttons, headers, status views, status cards, expandable rows, confirm sheets and other shared widgets |
| [movies](design/screens/movies.md) | The Movies list, search and refresh |
| [movie](design/screens/movie.md) | A movie's screen, its warning cards, its jump scare list, and switching movies |
| [timer](design/screens/timer.md) | The timer, background warnings, and ending a movie |
| [navigation](design/screens/navigation.md) | The tab bar and the now-playing bar |
| [settings](design/screens/settings.md) | The Settings menu, its areas and their rows |
| [warning test](design/screens/warning-test.md) | The background warning test |
| [walkthrough](design/screens/walkthrough.md) | How it works, in three steps |
| [about](design/screens/about.md) | About |

Describe each thing in one file only, and write one sentence per line: Git merges by line, so long lines conflict. Add a new screen as a new file and a row here.
A widget that several screens use is described in components, and a screen's file says only what differs there; the bottom bars and the fade under them are in navigation.

## Context drives everything

The app is used **in a dark movie theater, mid-movie, often while scared**. That means:
- **Dark theme by default.** Bright screens annoy other viewers and ruin the user's night vision.
- **Glanceable.** The essentials (time to the next scare, play/pause) are readable in under a second.
- **Large touch targets:** at least 48×48 dp, operable by feel.
- **Silent.**
  Haptics only, never sound: no tap or long-press anywhere plays a system sound.
  There is no sound anywhere: the iOS background warning plays a bundled silent sound so that it vibrates (see [timer](design/screens/timer.md)).
- **Spoilers follow the setting.** What each screen may reveal is under "Spoiler-free" in `docs/PRODUCT.md`.
- **The app keeps its current name**, and its logo is the ScaredyCat cat (see Logo).

## Logo

The artwork lives in `docs/design/logo/`: seven expressions, each in three versions.
The app bundles only the **no-fur** version (`scaredycat_<expression>.svg`), because every screen is dark.
Its face is see-through, so it only sits on `background` (near-black) or the dark violet screen background gradient, never on a card or a light fill.
- Movie and the timer show no logo, so the timer stays glanceable.
- **Expressions in the app** (peeking right and exasperated stay unused):
  - Normal: the Movies header, and the walkthrough's first step.
  - Peeking: Movies loading.
  - Confused: Movies empty (no search match or an empty list), and the warning test's question.
  - Frustrated: Movies error and offline.
  - Happy: About, and the warning test's "You're set".
- **`ScaredyCatLogo`** is the only component that draws it, from a `LogoExpression` and an `AppSizes` size, which never scales with text:
  - `logoMark`: beside the name.
  - `logoStatus`: in the Movies loading, error and empty states, and the walkthrough's first step.
  - `logoHero`: on About.
- **Always decorative:** hidden from screen readers, because the text beside it says everything. An error is never shown by the cat alone.
- **Dark theater:** static, never animated or glowing, no shadow, never on a light fill.
- **App icon:** the no-fur normal cat, as large as each platform's icon mask allows without clipping it, on a solid `background` fill on Android (adaptive: a `background` layer, cat inside the central 66%), iOS (flat square, no transparency, no baked-in corners) and web (cat inside the maskable safe circle: favicon, icons, and the manifest's background and theme colors).
  The icons are generated from `tool/app_icon/` and never edited by hand.
- **Launch splash:** native only, with no in-app splash screen, so it adds no delay.
  The no-fur normal cat, centered and 168 dp wide (smaller on Android 12+, where the OS sizes the icon), on solid `background`.
  It has no text, no animation and no fade, it looks the same in light and dark system themes, and it never shows white.
  The native files repeat the `background` value, so change them with it.
  They're generated from `tool/splash/` and never edited by hand.
  Web keeps its own loading state.

## Tokens

All design values live in code under `lib/ui/theme/`.
Widgets must read them from `Theme.of(context)` or the token classes and never hard-code colors, sizes or fonts.
This doc gives each token class's purpose and rules, never its values or a list of every token: the code under `lib/ui/theme/` is the only home of the values.

**Look:** dark, cinematic and calm: a premium utility, not a horror game.
A dark violet light at the top of each screen fading to near-black (OLED-friendly), purple taken from the cat artwork for brand and primary actions, and red only for a real warning.
Nothing glows, pulses or flashes.
Dark only, no light theme.
The countdown to the next scare is the main visual while watching.
The direction comes from `docs/design/inspiration/DESIGN_DIRECTION.md`, adopted where this file says so and never copied.

Each class below has one purpose line, then one line per rule that holds on every screen.
What a token is for on one screen goes in that screen's file, and on a shared widget in [components](design/components.md), so adding a token doesn't change this list.
A class that only one screen or component uses, such as `AppWarningTestLayout` or `AppSheetLayout`, is described only where that screen or component is.

- `AppSpacing`: the spacing scale (`xs` up to `xl`) and the layout roles built on it.
- `AppRadius`: corner radii, by kind of surface.
  A `capsule` end stays fully round as its surface grows with text.
- `AppSizes`: fixed sizes of components, named for what they size and shared where components match.
  A tap target never drops below 48 dp.
  A minimum height grows with large text instead of clipping.
- `AppColors`: the raw values of today's look, including the gradient stop, shadow and highlight colors.
  Only `AppPalette` reads it.
- `AppPalette`: every raw color of one look, with today's values as defaults, so another look lists only what differs.
- `AppLook`: everything that changes with the look, derived from one `AppPalette` and carried by the theme.
  Widgets reach every class below, down to `AppElevation`, through `AppLook.of(context)`.
- `AppColorScheme`: the dark `ColorScheme`, built role by role from the palette and never seeded.
  Widgets read colors only through it, or through the three classes below when a color has no `ColorScheme` role.
  It has no surface tint, and its `shadow` stays transparent so Material widgets never cast default shadows.
- `AppGlassColors`: the colors on the glass bars that have no `ColorScheme` role.
  White text and glyphs on glass use `onSurface`.
- `AppSurfaceColors`: the colors on raised cards, buttons and sheets that have no `ColorScheme` role.
  Text on cards uses `onSurface` and `onSurfaceVariant`.
- `AppTimerColors`: the colors on the timer ring that have no `ColorScheme` role.
- `AppGradients`: every gradient, built from the palette.
  Widgets read gradients only from here.
  Only `ScreenBackground` paints the screen backgrounds.
  Only `GlassSurface` paints the glass tints, and each tint has a `Solid` twin for when the blur is off.
- `AppElevation`: depth, as `SurfaceDepth`s: a shadow plus the light line inside the top edge.
  Shadows are black, because a lighter shadow would glow on the dark background.
  They are drawn only outside the shape, so they never darken glass.
  `AppElevation.glass` is used only by `GlassSurface`, and every other depth only through `RaisedSurface`, except that `DividedSliverCard` also paints the card depth.
  Each blur radius converts the mockup's CSS blur exactly.
- `AppTypography`: the display-font styles, the bundled `displayFamily` and the Material text roles.
- `AppContentTypography`: the system-font text of screens, cards and buttons.
- `AppTimerTypography`: the system-font text on the timer.
- `AppGlassTypography`: the system-font text on the glass bars.
- The system-font classes set sizes, weights and the mockups' line heights only (never Material's inherited 1.43), and each widget adds its color.
- `AppMotion`: durations, curves and distances.
  Widgets get every duration through `AppMotion.duration`, which is `Duration.zero` under reduce-motion (iOS Reduce Motion or Android Remove animations).
  `dotHold`, the hold before the timer's dot is grabbed, is not motion, so it's used directly.
  `standard` is for entering and moving, and `exit` for leaving.
  `slideOffset` is the only translation distance, and `rise`, a third of it, is for content that fades in (`FadeRiseTransition`).

**Colors** that every screen shares:
- `background`: near-black, under the screen gradients.
- `surface`: the first violet step above it, for cards and panels.
- `surfaceHigh`: the second step, for secondary controls and pressed states.
- `outline`: card borders and dividers.
- `textPrimary`: body text.
- `textMuted`: meta text.
- `accentFill`: the solid violet behind white text.
- `accent`: lilac, for icons and other accents.
- `nameAccent`: `Cat` in the app name.
- `error`: the warning color, used only for a real warning (an imminent scare, the major scare icon, errors).

These are palette (`AppPalette`) names.
Widgets get them through `AppColorScheme`, where role names differ: `ColorScheme.surface` is `background`, cards use `surfaceContainer`, `primary` is `accentFill`, `secondary` is `accent` and `tertiary` is `nameAccent`.

Text on a violet fill (`primary` and the `primaryButton` gradient) is white (`onPrimary`), at 4.5:1 or more.
`primary` is a fill only, never text or an icon on a dark surface (about 4.1:1 there); accent text and icons use `secondary`.
`secondary`, `tertiary`, `error` and both text colors reach 4.5:1 on `background`, `surfaceContainer` and the top of the background gradient.
Text pairs reach 4.5:1, checked by `test/ui/theme/theme_contrast_test.dart`.
The glass tints are the mockups' exact opacities.
Text and glyphs on glass reach 4.5:1 over the brightest content a tab can put behind the blur: a movie card's top with its white text spread through a tenth of it, saturated, and without the darkening fade.
The one exception, the owner's, is the imminent now-playing time in `error`: it keeps the mockup's red and glass and must reach 3.6:1 (it reaches 3.65:1).
It's large text (26 dp bold), so that's above WCAG's 3:1.
Checked by `test/ui/theme/glass_contrast_test.dart`.

Severity and state are never color alone: they always come with a label or an icon.
`caution` and `success` from the inspiration are not adopted until a feature needs them.

- **Type:** the `AppTypography` styles only.
  Bricolage Grotesque (bundled as one variable font, SIL OFL) for the app name, titles, section headings, stat numbers and countdowns; the system font for everything else.
  Each display style sets the font's `opsz` axis to its own size (clamped to 12–96) and `wght` to its weight, as the mockups' automatic optical sizing does, so large text gets the narrower large-size letterforms.
  `opsz` stays at the declared size when the user scales text.
  Section headings are sentence case, in `AppTypography.sectionHeading`.
  Text on the glass bars is never upper case.
  Every countdown style uses tabular figures.
- **Backgrounds:** `ScreenBackground` paints each screen's gradient under its `SafeArea`, so it reaches under the status bar.
  `background` is the gradient on every screen except the timer.
  `timerBackground` is the timer's, and much fainter.
  Scaffolds stay an opaque `background`, so a pushed screen never shows the one below during the transition.
- **Spacing and radius:** only from `AppSpacing`, `AppRadius` and the layout classes.
  **Elevation:** screens stay flat.
  Glass floats: the tab bar, the round glass buttons, the search field and the now-playing bar, all drawn by `GlassSurface`.
  Redesigned cards, primary buttons and the Switch movie sheet are raised, opaque surfaces drawn by `RaisedSurface`.
  Cards and panels not redesigned yet stay flat, with surface steps and `outline` borders.
- **Motion:** short and quiet, 120–350 ms, never decorative: opacity and small position shifts only, no bounce, scale-up, glow or idle motion, and nothing brighter at its peak than at rest.
  It confirms a change the user caused or a phase change, never blocks input (a new tap retargets a running transition), and is an instant cut under reduce-motion.
  The one exception to "never blocks input": the timer ignores touches for 300 ms after Watch Movie starts it, so a double tap can't pause it, and reduce-motion keeps that (#524).
  The countdown digits, rings, scare icons and cats never animate, except that the countdown's color change to `error` at 10 s fades over `AppMotion.fade` (owner, #230), and the halo round the timer's held dot fades over `AppMotion.quick` (#404).
  The one exception to "no idle motion" is continuous motion while waiting for the network: the stepping loading dots (`dotStep`, #326) and the turning pull-to-refresh arrow (`refreshTurn`, #266), both of which hold still under reduce-motion.
  The one exception to "no scale-up": the `StepPicker` option under a pressing or sliding finger grows by `skipOptionGrowth` over `AppMotion.quick`, and shrinks back when the finger leaves it (owner, #526, #533).
  The one exception to "small position shifts only" on a bar: as search opens and closes, the search field unrolls across the bottom bar and its glyph travels with it (#546).
  The one exception to "no bounce": past either end of the tab pages, their content follows the finger a little and returns to rest, without overshoot (#545).
  The approved transition table (T1–T13) is in the design spec on issue #220, except that the `error` change fades (above) and that in T3 a pushed screen enters over `screenEnter` and leaves over `screenExit` (owner, PR #273).
  Motion is reduced when the in-app Reduce motion value is on: the user's On or Off or, with Auto (the default), the system Reduce Motion / Remove animations value.
  It is applied once at the app root by overriding the `MediaQuery` values `AppMotion.isReduced` reads; no widget reads the setting itself.
  Reduce motion never changes the vibration at scares.
  **Haptics:** at each scare and on each tap of the walkthrough's "Try a warning" (the same vibration, #547), plus a light tap on grabbing the timer's dot and each time it's dragged to the start or the end (#404), when holding a skip arrow opens its picker (#403; picking adds none), and on play/pause, the skip arrows, Watch Movie and the Spoiler-free switch (#422) (one per accepted tap, whether the timer starts or the Switch movie sheet opens; the sheet's buttons and every other setting add none; no sound anywhere; the iOS background warning plays a bundled silent sound so that it vibrates).
- **Icons:** redesigned widgets use `AppGlyph`s only.
  Jump scare types have two glyphs: a minor scare is the `scareWarning` outline in `secondary`, and a major scare is the filled `scareWarningMajor` in `error`.
  The shape differs as well as the color, and the glyph always has its word beside it; on the timer, screen readers hear "Minor scare" or "Major scare".
  An unknown type keeps the outline, in `onSurfaceVariant`, and shows only in the scare list.

## Screens

| Screen | Purpose | States to design |
|---|---|---|
| Movies | Search and pick a movie (search opens here from any tab) | loading, error/offline, empty search, list; in backend builds also pulling, refreshing and the refresh failure notice |
| Movie | Scare summary, scare list, warning cards and Watch | idle (background warnings not asked or denied; the offer to test them, once; vibration unavailable), playing, paused, finished |
| Settings | Pick an area of settings, or open How it works or About | no areas, menu |
| Settings area | Adjust one area; each change saves at once | sections, save error |
| Warning test (pushed from Warnings) | Check that a background warning is felt with the phone locked | start, permission unknown, notifications off, waiting, question, felt, not felt, app still open, came back early, send error |
| Walkthrough (pushed from Settings) | Learn how the app works, and feel a warning | step 1 (not tried, tried, vibration unavailable), step 2, step 3 (switch on, off, save error) |
| About (pushed from Settings) | App info | — |

**Layouts (target):** every screen has `screenEdge` on each side and `stackGap` between blocks, with `AppHeader` or a back row on top.

## Accessibility

- Text contrast of at least 4.5:1, even on the dark theme.
- Every icon button has a semantic label.
- Supports system text scaling up to 200% without clipping.

## Visual verification

Every screen and component state has a **golden test**. A UI change is reviewed by comparing the golden images in the PR.
