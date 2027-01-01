# Tab bar and now-playing bar

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Tab bar** (`TabDock`): our own `GlassTabBar`, a floating capsule `GlassSurface` at least `dock` high, inset by `dockEdge` on each side, with the shell's one `dockAction` (the round search button) beside it after a `dockGap` on every tab, so the bar is the same size on every tab.
  Inside its edge and `tabBarPadding`, the tabs (`GlassTab`) share the width equally: each is its glyph over its label with a `tabIconGap`, centered.
  The selected tab fills its whole cell with a `tabPill` pill (`tabPill` radius) and is `tabSelected` with `tabLabelSelected`; the others are `tabUnselected` with `tabLabel`, so selection shows by the pill and weight, not color alone.
  Tab labels stop growing at `tabLabelMaxTextScale`, as Material's tab bar did.
  A tab tap slides the pages sideways like a completed swipe, with the pill and labels following the same position (`move`, `standard`).
  A tap on the other tab mid-slide turns the slide around from where it is, a tap on the tab it's heading to does nothing, and a touch grabs the pages as during a swipe settle.
  Under reduce motion a tap is a cut.
  The search button cuts to Movies as search opens, without a slide.
  A sideways drag on the pages (#375) moves them 1:1 with the finger, with the pill and labels following the same position; on release they settle on the next tab over `move` with `standard` if the drag passed `tabSwipeCommit` (half the width) or the release speed passed `tabSwipeFlingVelocity` (700 dp/s) toward it, and otherwise spring back.
  Past either end, only the tab pages' content follows the finger, by `slideOffset × d ÷ (d + slideOffset)`, where `d` is the finger's distance past the point where the pages stopped.
  On release it returns to rest over `move` with `standard`, with no overshoot, while the pill, labels, bars and background stay still and the selected tab doesn't change.
  Reversing unwinds the pull before the pages move.
  No wrap or haptic at the ends, and under reduce motion nothing moves or fades there.
  Only a drag that starts mostly horizontal is taken; swiping is off while search is open; a touch during a settle grabs the page; under reduce motion a swipe cuts on release.
  A touch that grabs a slide or a settle and strays no more than `tabSwipeSlop` (8 dp) sideways counts as a still touch: on release the pages finish where they were heading.
  The bars stay fixed, and a page fully off screen is offstage.
  Each tab is a silent tap target (no splash), and screen readers hear one selectable button per tab ("Movies, Tab 1 of 3").
  On iOS the bars' bottom edge sits `iosHomeIndicatorOverlap` into the home indicator inset (26 above the edge with a 34 inset); elsewhere they stay clear of the whole system inset; never less than `floatingBarGap` above the edge, and `sm` above the keyboard while one shows.
  A dark `bottomFade`, full width, lies over the content and under the bars, and ignores touches: `bottomFadeHeight` high on the tabs, and on Movie, Settings areas and About the bar area plus the content still below the screen, capped at `bottomFadeHeight` (`BottomFade.barArea`), so it follows both the scroll and the bar as it comes and goes.
  Tab screens scroll behind the whole bottom bar (the now-playing bar and the tab bar) and pad their ends so the last row still scrolls clear of it.
- **Now-playing bar** (`NowPlayingBar`): on every tab, above the tab bar, and at the bottom of another movie's screen, while a movie is playing, paused or finished; hidden when idle and on the playing movie's own screen.
  A tap from another movie's screen replaces that screen with the playing movie's, so Back goes to the list.
  It floats: an `accent` `GlassSurface` with `capsule` radius (a pill), inset by `dockEdge` on each side, with a `floatingBarGap` margin above it and a `dockGap` between it and the tab bar (none on a movie's screen, which has no tab bar, so the bar sits where the tab bar would).
  Both screens place it with `FloatingBottomBar`.
  The bar owns that margin, so a hidden bar leaves no gap.
  Its `nowPlaying…` spacing and sizes below are in `AppNowPlayingLayout`; `nowPlayingLabel` and `nowPlayingTitle` are text styles and are not.
  Inside its edge, with `nowPlayingStart` and `nowPlayingEnd` padding, `nowPlayingVertical` above and below the text and the value, and `nowPlayingGap` gaps: on the left, `NowPlayingToggle`, a `nowPlayingToggle` (48 dp) square tap box centered on a small `NowPlayingProgressRing` (`nowPlayingRing` box, a `nowPlayingRingStroke` arc at `nowPlayingRingRadius` in `onAccentMuted`, clockwise from the top with round caps, on a faint `ringTrack`; the movie's progress from `PlaybackController.progress`) with the `pause` glyph while playing or the `play` glyph while paused inside it (`nowPlayingToggleIcon`, white `onSurface`, swapping with the `AppMotion` fade).
  The box adds 6 dp around the ring, so the ring and the text sit where 12 dp of padding would put them, and it needs no vertical padding to fit the bar.
  Tapping anywhere in the box toggles playback in place through `PlaybackController.toggle`, the timer's own call, and never opens the timer; pressed is a faint `ringTrack` disc on the ring, fading over `quick`, with no splash, haptic or sound.
  Once the movie has finished the box holds only the ring, with no glyph and no tap.
  Then the phase label (`nowPlayingLabel` in `onAccentMuted`, the timer's words in sentence case) over the title (`nowPlayingTitle` in white, 1 line, ellipsized) after a `nowPlayingLabelGap`, then the value (the time in `countdownCompact`, white, `error` when imminent, growing no further than `largeTextScale`; frozen in white while paused; nothing after the last scare; a check in `accent` when finished).
  No chevron.
  The rest of the card (not its margins or the toggle's box) is a tap target, at least `nowPlayingBarHeight` high and growing with text while the margins stay fixed, that opens the movie's timer; pressed is `surfaceHigh`, with no haptic or sound.
  It hides while search is open.
  It appears by fading in while rising `AppMotion.rise` (8 dp) and disappears by fading only, both over `fade` with its margin growing and collapsing with it, and changes label with the `AppMotion` fade (all instant with reduce-motion); it never pulses, and never shows a scare's type, time, description or count.
  Screen readers get two nodes: the bar's button ("Now playing: <title>. <label>, <time in words>. Opens the movie."), and inside it the toggle's own button, "Pause movie" while playing and "Resume movie" while paused (none once finished).
  They hear only label changes, never each second.
  "Back to movies" on the finished screen ends the session and hides it; system Back keeps it.
