# Design

Owner: **designer**. *Draft written from the existing code. The designer turns it into a full design system.*

**The redesign has shipped,** except for the parts still listed in [Moonlit glass](design/redesign/README.md): the Settings areas.
This file describes the app as it is today.
A PR that builds one of those parts updates this file for that part.

## Files

This file has the rules for every screen. The rest is split up, so that you read only what you need and PRs for different screens don't conflict. **Read this file, [components](design/components.md) and the file of each screen you work on.**

| File | Covers |
|---|---|
| [components](design/components.md) | Surfaces, buttons, headers, status views and other shared widgets |
| [movies](design/screens/movies.md) | The Movies list, search and refresh |
| [movie](design/screens/movie.md) | A movie's screen, its jump scare list, and switching movies |
| [ready](design/screens/ready.md) | Ready and its status cards |
| [timer](design/screens/timer.md) | The timer, and ending a movie |
| [navigation](design/screens/navigation.md) | The tab bar and the now-playing bar |
| [settings](design/screens/settings.md) | The Settings menu, its areas and their rows |
| [warning test](design/screens/warning-test.md) | The background warning test |
| [about](design/screens/about.md) | About |

Describe each thing in one file only, and write one sentence per line: Git merges by line, so long lines conflict. Add a new screen as a new file and a row here.

## Context drives everything

The app is used **in a dark movie theater, mid-movie, often while scared**. That means:
- **Dark theme by default.** Bright screens annoy other viewers and ruin the user's night vision.
- **Glanceable.** The essentials (time to the next scare, play/pause) are readable in under a second.
- **Large touch targets:** at least 48×48 dp, operable by feel.
- **Silent.**
  Haptics only, never sound: no tap or long-press anywhere plays a system sound.
  There is no sound anywhere: the iOS background warning plays a bundled silent sound so that it vibrates (see Ready).
- **Spoilers follow the setting.** What each screen may reveal is under "Spoiler-free" in `docs/PRODUCT.md`.
- **The app keeps its current name**, and its logo is the ScaredyCat cat (see Logo).

## Logo

The artwork lives in `docs/design/logo/`: seven expressions, each in three versions.
The app bundles only the **no-fur** version (`scaredycat_<expression>.svg`), because every screen is dark.
Its face is see-through, so it only sits on `background` (near-black) or the dark violet screen background gradient, never on a card or a light fill.
- **Expressions in the app:** normal (the Movies header), peeking (Movies loading), confused (Movies empty: no search match or an empty list, and the warning test's question), frustrated (Movies error and offline), happy (About, and the warning test's "You're set").
  Peeking right and exasperated stay unused.
  Movie, Ready and the timer show no logo, so the timer stays glanceable.
- **`ScaredyCatLogo`** is the only component that draws it, from a `LogoExpression` and an `AppSizes` size: `logoMark` beside the name, `logoStatus` in the Movies loading, error and empty states, and `logoHero` on About.
  The sizes never scale with text.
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

| Token class | Purpose |
|---|---|
| `AppSpacing` | The spacing scale (`xs` up to `xl`) and the layout roles built on it: `screenEdge` on each side of a screen, `stackGap` between blocks, `floatingBarGap` above a floating bar and as the least gap below the bottom bars, and the bottom bars' own roles: `dockEdge` on each side, `dockGap` between the bars, `iosHomeIndicatorOverlap`, and the padding and gaps inside the tab bar, the now-playing bar and the search field. The redesigned screens add `headerTop` above the header, the header, heading, row and status roles, Movie's stats, hint and scare row roles, the Switch movie sheet's roles, Settings' title, row and switch roles and `sectionGap` above a card with no heading, About's body and build info roles, and `timerBottom` below the timer's control. |
| `AppRadius` | Corner radii by kind of surface: `raisedCard` for the redesign's `AppCard`, `sheet` for the Switch movie sheet, `capsule` for fully round ends (the primary and secondary buttons, the adjust-time buttons, the play/pause control, the tab bar, the round glass buttons, the search field, the now-playing bar and the Settings switch's track and thumb), which stay round as a surface grows with text, `tabPill` for the selected tab, and `glyphTile` for the tile behind a Settings menu row's glyph. |
| `AppSizes` | Fixed sizes of components, such as minimum tap targets, icons, bars and the logo (`logoMark`, `logoStatus`, `logoHero`), named for what they size and shared where components match. A tap target never drops below 48 dp, and a minimum height grows with large text instead of clipping. |
| `AppColors` | The raw palette, including the gradient stop colors, plus the shadow and highlight colors. Only `AppColorScheme`, `AppGradients`, `AppElevation`, `AppGlassColors`, `AppSurfaceColors` and `AppTimerColors` read it. |
| `AppGlassColors` | The colors drawn on the glass bars that have no `ColorScheme` role: the tab labels and glyphs (`tabSelected`, `tabUnselected`), the selected tab's `tabPill`, and the now-playing bar's `onAccentMuted` label and ring with its faint `ringTrack`. White text and glyphs on glass use `onSurface`. |
| `AppTimerColors` | The colors drawn on the timer ring that have no `ColorScheme` role: its `track`, the orange `dot` at the arc's tip, and `dotImminent`, the lilac dot while a scare is imminent. The arc is `AppGradients.timerRing`. |
| `AppSurfaceColors` | The colors drawn on the raised cards and buttons that have no `ColorScheme` role: the `hairline` between a card's rows or cells, a row's `chevron`, a pressed row's `rowPressed`, the `glyphTile` behind a Settings menu row's glyph, the secondary button's `secondaryFill` and `secondaryEdge`, `raisedButtonFill`, the primary button's see-through fill over its gradient, the buttons' pressed fills `primaryPressed` and `secondaryPressed` (their white label at 10%, the overlay Material painted before), `noInkHighlight`, which switches Material's own pressed highlight off, the Switch movie sheet's `sheetBody` text, the `scrim` behind it and `sheetFill`, the Material sheet's see-through fill, Ready's `instruction` text (the same color as `sheetBody`), and About's `aboutBody` text. Text on cards uses `onSurface` and `onSurfaceVariant`. |
| `AppColorScheme` | The dark `ColorScheme`, built role by role from `AppColors` and never seeded. Widgets read colors only through it. It has no surface tint, and its `shadow` stays transparent so Material widgets never cast default shadows. |
| `AppGradients` | Every gradient, built from `AppColors`: `background` (the violet light at the top of a screen, an ellipse 120% of the width by 46% of the height through `EllipseGradientTransform`) and the fainter radial `timerBackground` (an ellipse 110% of the width by 40% of the height from the top, through `EllipseGradientTransform`), both painted only by `ScreenBackground`; `primaryButton`; `sheet`, the Switch movie sheet; the glass tints, painted only by `GlassSurface`: `glass` (plain) and `glassAccent` (the brighter violet now-playing bar), each with a `Solid` twin for when the blur is off (`glassSolid` is `card`); `bottomFade`, the dark fade under the bottom bars; and `timerRing`, the timer ring's arc. Widgets read gradients only from here. |
| `AppElevation` | Depth, as `SurfaceDepth`s: a shadow (black, because a lighter shadow would glow on the dark background, and drawn only outside the shape, so it never darkens glass) plus the light line inside the top edge. `glass` is used only by `GlassSurface`; `card`, `button` and `AppElevation.sheet` (cast upward) only through `RaisedSurface`. Each blur radius converts the mockup's CSS blur exactly. Also glass's backdrop `glassBlurSigma`, the `glassSaturation` applied after it, and the thin `glassEdge` (plain) and `glassAccentEdge`. |
| `AppTypography` | The text styles and the bundled `displayFamily`, a variable font whose `opsz` follows each style's size and `wght` its weight (through `DisplayAxes`). In the display font: `display` (`displaySmall`, the app name), the screen title in `ScreenHeader` (`headlineLarge`), `headline` (`headlineSmall`, screen titles and stat numbers), a tab screen's title (`tabTitle`), section headings (`titleMedium`, through `AppTypography.sectionHeading` in the text color), status titles (`statusTitle`), Movie's stat numbers (`statNumber`), the sheet's heading (`sheetHeading`), the timer's `countdown` (`mm:ss`) and smaller `countdownLong` (`h:mm:ss`), and the now-playing bar's `countdownCompact`, all with tabular figures. In the system font: `title` (`titleLarge`), running text `body` (`bodyLarge`), `AppTypography.muted` (body) and `AppTypography.label` (small labels, upper-cased by the widget), both in the muted text color. |
| `AppContentTypography` | The system-font text of the redesigned screens, cards and buttons, from the redesign's exact values: `detailLine` (a movie's details under its title), `rowTitle` and `rowDetail` (a Movies row), `settingTitle` and `settingHelp` (a Settings row), `scareTime` (tabular figures) and `scareType` (a scare row), `statLabel` and `hint` (Movie), `sheetBody` (the Switch movie sheet), `instruction` (Ready's, the same as `sheetBody`), `statusMessage` (a status card's words), `statusDetail` (a status view's detail), `button` (the primary and regular secondary labels), `secondaryButton` (the in-card secondary labels), `textAction` (a `TextActionButton`'s label, `scareType` at w600), and the timer's `timerLabel`, `elapsed` and `adjustLabel`. Like `AppGlassTypography`, sizes, weights and the mockup's line heights only; each widget adds its color. |
| `AppAboutTypography` | About's system-font text, the same kind of styles as `AppContentTypography`, kept apart only for that file's size limit: `body` and `buildInfo` (tabular figures). |
| `AppGlassTypography` | The system-font text on the glass bars, from the redesign's exact values, all with no letter spacing: `tabLabel` and the heavier `tabLabelSelected`, `nowPlayingLabel`, `nowPlayingTitle` and `searchInput`. Sizes, weights and the mockup's line heights (`height` = line height ÷ font size, never Material's inherited 1.43); each widget adds its color. Tab labels stop growing at `tabLabelMaxTextScale`, as Material's tab bar did. |
| `AppMotion` | Durations `quick` 120 ms, `fade` 150 ms, `move` 250 ms, `sheet` 300 ms, and for pushed screens `screenEnter` 350 ms and `screenExit` 250 ms; `dotStep` 1 s, one step of the loading dots, and `refreshTurn` 1 s, one turn of the pull-to-refresh arrow and the shortest hold while refreshing, the only continuous motion and used only while waiting for the network; `noticeDuration` 8 s, how long the refresh failure notice stays; curves `standard` (ease-out cubic, entering and moving) and `exit` (ease-in cubic, leaving); `slideOffset` 24 dp, the only translation distance, and `rise`, a third of it (8 dp), for content that fades in (`FadeRiseTransition`). Widgets get every duration through `AppMotion.duration`, which is `Duration.zero` under reduce-motion (iOS Reduce Motion or Android Remove animations). |

**Colors:** a near-black `background` under the screen gradients, two violet surface steps above it (`surface` for cards and panels, `surfaceHigh` for secondary controls and pressed states), translucent glass tints (`glass`, `glassAccent`) with opaque twins, their edges and highlight, the bars' own foregrounds (`tabSelected`, `tabUnselected`, `tabPill`, `onGlassAccentMuted`, `nowPlayingRingTrack`) and the `bottomFade` stops, an `outline` for card borders and dividers, two text colors (`textPrimary` for body, `textMuted` for meta text), `accentFill`, the solid violet behind white text (primary buttons, the play control, progress, an on switch), the lilac `accent` for icons, the selected tab and other accents, `nameAccent` for `Cat` in the app name, `timerDot` and `ringTrack` for the timer ring, and `error`, the warning color, used only for a real warning: an imminent scare, the major scare icon, errors.
These are palette (`AppColors`) names.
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
  The `h:mm:ss` countdown is 80, the mockup size.
  Section headings are sentence case.
  `label` is always upper case and the glass bars' text never is, and `countdown` uses tabular figures.
- **Backgrounds:** `ScreenBackground` paints each screen's gradient under its `SafeArea`, so it reaches under the status bar: `background` on the tabs, Movie and Ready, `timerBackground` on the timer.
  Scaffolds stay an opaque `background`, so a pushed screen never shows the one below during the transition.
- **Spacing and radius:** `AppSpacing` and `AppRadius` only.
  **Elevation:** screens stay flat.
  Glass floats: the tab bar, the round glass buttons, the search field and the now-playing bar, all drawn by `GlassSurface`.
  Redesigned cards, primary buttons and the Switch movie sheet are raised, opaque surfaces drawn by `RaisedSurface`.
  Cards and panels not redesigned yet stay flat, with surface steps and `outline` borders.
- **Motion:** short and quiet, 120–350 ms, never decorative: opacity and small position shifts only, no bounce, scale-up, glow or idle motion, and nothing brighter at its peak than at rest.
  It confirms a change the user caused or a phase change, never blocks input (a new tap retargets a running transition), and is an instant cut under reduce-motion.
  The countdown digits, rings, scare icons and cats never animate, except that the countdown's color change to `error` at 10 s fades over `AppMotion.fade` (owner, #230).
  The one exception to "no idle motion" is continuous motion while waiting for the network: the stepping loading dots (`dotStep`, #326) and the turning pull-to-refresh arrow (`refreshTurn`, #266), both of which hold still under reduce-motion.
  The approved transition table (T1–T13) is in the design spec on issue #220, except that the `error` change fades (above) and that in T3 a pushed screen enters over `screenEnter` and leaves over `screenExit` (owner, PR #273).
  The back button and title shared by Movie and Ready stay still and opaque while Ready enters and leaves; the rest of the page follows T3 (#278).
  Motion is reduced when the in-app Reduce motion value is on: the user's On or Off or, with Auto (the default), the system Reduce Motion / Remove animations value.
  It is applied once at the app root by overriding the `MediaQuery` values `AppMotion.isReduced` reads; no widget reads the setting itself.
  Reduce motion never changes the vibration at scares.
  **Haptics:** at each scare, plus a light tap on play/pause, the adjust-time buttons and Watch Movie (one per accepted tap, whether Ready or the Switch movie sheet opens; the sheet's buttons add none; no sound anywhere; the iOS background warning plays a bundled silent sound so that it vibrates; Start has no haptic).
- **Icons:** redesigned widgets use `AppGlyph`s only.
  Jump scare types use the `scareWarning` glyph in the type's color (`error` major, `secondary` minor, `onSurfaceVariant` unknown), always beside the type's label; the mockups draw only Minor, so the other types reuse its glyph.

## Screens

| Screen | Purpose | States to design |
|---|---|---|
| Movies | Search and pick a movie (search opens here from any tab) | loading, error/offline, empty search, list; in backend builds also pulling, refreshing and the refresh failure notice |
| Movie | Scare summary, scare list and Watch | idle, playing, paused, finished |
| Ready | Start the timer when the movie itself begins | background warnings not asked, on, off; the offer to test them (once); vibration unavailable |
| Settings | Pick an area of settings, or open About | no areas, menu |
| Settings area | Adjust one area; each change saves at once | sections, save error |
| Warning test (pushed from Warnings) | Check that a background warning is felt with the phone locked | start, permission unknown, notifications off, waiting, question, felt, not felt, app still open, came back early, send error |
| About (pushed from Settings) | App info | — |

**Layouts (target):** every screen has `screenEdge` on each side and `stackGap` between blocks, with `AppHeader` or a back row on top.

## Accessibility

- Text contrast of at least 4.5:1, even on the dark theme.
- Every icon button has a semantic label.
- Supports system text scaling up to 200% without clipping.

## Visual verification

Every screen and component state has a **golden test**. A UI change is reviewed by comparing the golden images in the PR.
