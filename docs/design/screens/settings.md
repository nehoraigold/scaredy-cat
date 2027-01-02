# Settings

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

**Settings layout:** the second and last bottom-nav tab, with the Settings sliders glyph.
`screenEdge` sides, scrolling as a whole behind the bottom bar and ending `screenEdge` plus the bottom inset clear of the edge, as Movies does.
`headerTop` plus `settingsTitleTop` below the top safe area, `headingInset` in from the start, the `TabTitle` "Settings".
Then the menu: an untitled `SettingsSectionView` holding one `SettingsAreaRow` per area shown on this platform, in order.
An area with no settings on this platform is hidden.
A row opens its area's screen.
The menu card is left out when no area shows.
- **About card:** always last and on every platform, in its own untitled `SettingsSectionView` (so `sectionGap` above it), with two `SettingsAreaRow`s.
  The first has the `help` glyph, the title "How it works" and no summary, and opens the [walkthrough](walkthrough.md) (#547).
  The second has the About glyph, the title "About" and the running version as its summary ("Version 0.0.1", or "Version unknown" so the row keeps its size), and opens About.
  The `help` glyph is a question mark in a ring the size of the About glyph's.
- **No areas** (on a platform where no area shows): the title, then only the About card. There is no empty state.
- **General** (every platform, the `gear` glyph, first in the menu): its summary is "Spoiler-free" while that setting is on, and none while off (#422).
  Its screen has one untitled section with one `SettingsSwitchRow`, "Spoiler-free", help text "Show only what you need to brace for the next scare", on by default, and a choice is kept across restarts (#523).
  Each flip gives one light haptic and no sound; no other setting has a haptic.
  A change applies at once, with no restart; what it hides on Movie is in [movie](movie.md).
  Until the saved choice is read at startup, or if it can't be, the app shows only what spoiler-free shows, and the switch and summary show on.
  In a build with a backend, a second section, "Share diagnostics", has two `SettingsSwitchRow`s, each kept across restarts:
  "Crash reports", help text "Crashes and failed warnings. No personal or movie details", on by default (#543).
  "Usage data", help text "Timer and settings actions. No personal or movie details", off by default (#536).
  Neither changes what the other records, sends or deletes.
  While one is off, none of its data is recorded or sent, and turning it off deletes what wasn't sent yet.
  Turning Usage data on or off is never recorded itself.
  Sending shows nothing, not even when it fails.
  A build with no backend has neither the heading nor the rows.
  They add nothing to the area's summary.
  The `gear` glyph is an outline with 8 teeth around a round hole.
- **Warnings** (every platform, the `vibrate` glyph): its summary is the lead time, "At scare", "3 s before", "5 s before" or "10 s before", then " · Major only" under Major only ("3 s before · Major only").
  Its screen has an untitled section with two `SettingsSelectorRow`s.
  "Warn me", help text "How long before each jump scare", has the options **At scare**, **3 s** (the default), **5 s** and **10 s** (#72).
  Each warning comes that long before its scare, in the app and in the background; the countdown still runs to the scare itself, so its label reads "Next scare in".
  "Warn me about", help text "Major only skips the minor ones", has the options **All scares** (the default) and **Major only** (#249).
  Major only skips minor scares in the warnings, the vibration and the countdown alike; a scare of unknown type counts as major.
  Under Major only the countdown label reads "Next major scare in" (timer and now-playing bar), screen readers hear "42 seconds to the next major scare", and "No more warnings" shows once no major scare is left, even if minor ones remain.
  No label says which scares were skipped.
  A choice saves at once, is kept across restarts and applies to scares not yet warned about, even mid-movie; a filter change cross-fades the timer label.
  Where background warnings can arrive (Android and iOS phones, not the web or desktop), a second untitled section holds one `SettingsActionRow`, "Test background warning", whose second line is the last result: "Not tested yet", "Felt on your phone", "Felt on your watch" or "Not felt" (#356).
  It opens the warning test, and follows a new result at once.
- **Display & Motion** (every platform, the `moon` glyph): its summary is "Reduce motion on" while the effective value is on, and none while off.
  Its screen starts with an untitled section with one `SettingsSelectorRow`, "Reduce motion", help text "Auto matches your system settings" (it doesn't change with the choice), and the options **Auto** (the default), **On** and **Off** (#305).
  Auto follows the phone's Reduce Motion or Remove animations setting, live even while the screen is open; On and Off override it.
  The selector shows the stored choice, not the effective value, so Auto stays selected while the phone's setting is on.
  A choice saves at once and is kept across restarts; Auto is stored as no value, so a choice saved before #305 shows as On or Off.
  The new choice applies first, then the pill moves under it: when motion is reduced after the tap (On, or Auto with the phone's setting on) it cuts, even when motion wasn't reduced before; when it isn't (Off, or Auto with the phone's setting off) it slides over `move`, even when motion was reduced before.
  So Off → On cuts and On → Off slides.
  A second section, "During the movie", has one `SettingsSwitchRow`, "Keep screen on", help text "Uses more battery and adds light in a dark theater", off by default and kept across restarts.
  While it is on, the screen stays awake only while the timer runs and the app is on screen, never while paused, finished or idle; a change applies at once.
  It adds nothing to the area's summary.
- **Developer** (dev builds only, `BUILD_MODE=dev`; the `wrench` glyph, after Display & Motion): its summary is "Dev build".
  Its screen has one section, "This build", of `SettingsInfoRow`s: **Version** ("0.0.1 (1)", "0.0.1" with no build number, or "Unknown"), **Build mode** ("Dev") and **Data source** ("Bundled", or the backend's host alone, such as "api.example.com", never the full URL).
  Nothing loads or fails: the values are fixed at startup.
  A release build has no Developer row and its Settings menu is unchanged (#373).
  The `wrench` glyph is an open-end wrench at 45°, with its head at the top right.
- `SettingsAreaRow`: a `CardRowInk` row with `settingRowVertical` above and below, `settingRowSide` at the sides and `settingRowGap` between its parts: a `GlyphTile` (the area's glyph at `glyphTileIcon` in `secondary`, centered on a `glyphTile` square of `glyphTile` fill and `glyphTile` corners), the title in `settingTitle` (`onSurface`) over an optional summary of the area's current values in `settingHelp` (`onSurfaceVariant`) with `rowTextGap`, then the `rowChevron` in `chevron`.
  A null or empty summary shows no second line.
  It grows with large text.
  Screen readers hear one button: the title, then the summary.
- `SettingsActionRow`: a `SettingsRow` that opens something instead of changing a value: the title over optional help text, then the `rowChevron` in `chevron`.
  Screen readers hear one button: the title, then the help text.
- **Settings area** (pushed over the shell, like Movie): `headerTop` below the top safe area, then `ScreenHeader` with the area's title (it wraps), then the save error card, then one `SettingsSectionView` per section.
  It has the now-playing bar at the bottom, placed as on Movie, and no tab bar or search button; it scrolls behind the bar over a scroll-aware `BottomFade` (`ScrollAwareBottomFade`), as on Movie, so at the end the last card ends `screenEdge` clear of the bar area.
  Back (the header button, system Back or the iOS edge swipe) returns to Settings.
  There is no Save button: a change saves at once and survives a restart.
- **Loading:** none. A row shows its default until the stored value is read. A failed read keeps the default, with no error, except that Crash reports then shows off, so a choice to opt out is never overridden.
  For the same reason, if a save of Crash reports fails before its stored value is read, it shows off until it is read (#557).
  Usage data is off by default, so it shows off in all of these cases, and nothing under Share diagnostics is sent until its stored value is read (#536).
- **Save error:** on an area's screen, a failed save puts the row back and shows a `StatusCard` between the header and the first section, with `headingTop` above it (`scareWarning`, "Couldn't save that setting. Try again.", `error` styling), which fades out on the next successful change (instant with reduce-motion).
  Opening an area forgets an earlier failure, so an area never opens with another's error.
  Nothing moves while there is no error.
  No snackbar or dialog.
  The menu never shows it.
- `TabTitle`: a tab screen's title in `tabTitle` (`onSurface`), a header for screen readers.
- `SettingsSectionView`: a sentence-case `SectionHeading` with `headingTop` above, `headingBottom` below and `headingInset` at the start, or, with no title, only `sectionGap` above, then one `DividedCard` of its rows with full-width hairlines.
  Each row is at least `settingRowHeight` high counting the hairline above it (the mockup's rows are border-box), so a row after a line is 1 dp shorter.
- `SettingsRow`: the shell of every setting, a row with `settingRowVertical` above and below and `settingRowSide` at the sides: the title in `settingTitle` (`onSurface`) over optional help text in `settingHelp` (`onSurfaceVariant`, wrapping) with `rowTextGap`, then `settingRowGap` and the control, vertically centered.
  It grows with large text.
  The whole row is the only tap target, silent and with no splash, and screen readers hear it as one node: title, help text, then the control's state.
  It is a `CardRowInk` with its pressed fill, except on/off rows, which have no pressed fill (#470).
  Later control kinds reuse this shell.
- `SettingsSwitch`: the on/off control, never Material's `Switch`.
  A `switchTrack` capsule with `switchPadding` inside and a `switchEdge` edge drawn inside it, `primary` fill and edge when on, `outline` fill and `onSurfaceVariant` edge when off, and a white `switchThumb` capsule at the end when on and the start when off (so it flips in right-to-left text).
  The thumb slides and the colors fade over `quick` with `standard`, instant with reduce-motion (T10 of #220).
  It keeps its size at large text, reports its toggled state, and takes no taps itself.
- `SettingsSwitchRow`: a `SettingsRow` with a `SettingsSwitch`. A tap anywhere on the row flips it once.
  Pressing or holding it draws no pressed fill.
- `SettingsInfoRow`: a read-only fact, the `SettingsRow` shell with no ink, no pressed state and no tap: the title in `settingTitle`, then the value in `settingHelp` (`onSurfaceVariant`), end-aligned and taking at most half the row's free width, wrapping beyond that (never truncated).
  Screen readers hear one node, the title then the value, not a button (#373).
- `ChoiceSelector`: one choice out of a few, side by side, in the style of "Warn me" (#72).
  A capsule track of `selectorTrack` fill with a `selectorEdge` (1 dp) edge drawn inside it and `selectorTrackPadding` inside, holding equal-width options, each at least `selectorOption` (44) high and growing with large text (labels wrap only between words, the options stay side by side).
  If a label's longest word wouldn't fit its option, every label scales down together until it does, so the options keep one text size (#72).
  Behind them, a `primary` capsule pill slides to the selected option (`SlidingPill`, over `move` with `standard`, under the reduce-motion value after the tap).
  Labels in `selectorLabel`, centered: `onPrimary` when selected and `AppSurfaceColors.selectorLabel` otherwise, cross-fading over `quick`.
  Each option is a silent tap target with the `rowPressed` `PressedFill` in a capsule; tapping the selected option does nothing.
  Screen readers hear one radio group, named by the row's title, with one radio button per option.
  Selection shows by the pill and the label ink, never by color alone.
- `SettingsSelectorRow`: a setting with more than two choices.
  `settingRowSide` at the sides and `selectorRowVertical` above and below: the title over optional help text, as in `SettingsRow`, then `selectorRowGap` and a full-width `ChoiceSelector`.
  The row itself takes no taps; the options are its only targets.
- Setting titles and help text stay spoiler-free.
