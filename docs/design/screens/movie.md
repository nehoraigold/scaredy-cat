# Movie

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Movie:** `headerTop` below the top safe area, then `ScreenHeader` with the title, and `MovieDetails` when the movie has any: up to two start-aligned `detailLine` lines in `onSurfaceVariant` with no gap between them, year and runtime ("1963 · 1 h 52 min") then "Directed by …".
  A missing detail (blank text, or a runtime under 1 minute) is left out, and a movie with none has no block and no gap.
  Screen readers hear each line once, with a comma for the dot.
  Idle only, never on Ready or the timer.
  Then, after `headerBottom`, the `ScareSummary`: one horizontal `DividedCard` of three equal cells (total, major, minor, derived from the scares), each `statVertical` above and below, its number in `statNumber` (white) over its label in `statLabel` (`onSurfaceVariant`) with `statGap`, one merged node for screen readers, and scaled down rather than broken at large text.
  After `stackGap`, the `PrimaryActionButton` "Watch Movie" with the Play glyph, then the hint in `hint` (`onSurfaceVariant`, centered) `hintTop` below it and `hintInset` in from each side.
  Then the "Jump scares" heading (`headingTop`, `headingBottom`, `headingInset`, as on Movies) and one `DividedCard` of `JumpScareTile`s with full-width hairlines.
  A movie with no scares can't be started: the stats card, Watch Movie, the hint, the heading and the scare card are all left out, and `NoJumpScaresCard` (one `StatusCard` with the `checkCircle` glyph, "No jump scares. Sit back and enjoy the movie." and no action) follows the header after `headerBottom` (#307).
  The screen scrolls behind the now-playing bar over a scroll-aware `BottomFade` (`ScrollAwareBottomFade`): the bar area (the bar, its gaps and the bottom inset, so just the inset while no bar shows) plus however much of the list is still below the screen, up to `bottomFadeHeight`.
  So it's full while plenty of list remains, shrinks and grows back with the scroll over the last `bottomFadeHeight`, and at the end (or on a list that fits) covers only the bar area, where the last row ends `screenEdge` clear of it.
  And the bar sits where the tab bar sits on the tabs.
  - `JumpScareTile`: an `ExpandableCardRow` `scareRowHeight` high counting the hairline above it (the mockup's rows are border-box), growing with text, `rowStart` in from both sides and `scareRowGap` between: the type's `scareWarning` glyph at `scareIcon`, the time (`scareTime`, white, tabular figures, never wrapped), the type label (`scareType`, `onSurfaceVariant`), and the chevron.
    At large text the type moves under the time.
    A tap shows the description (`rowDetail`, `onSurfaceVariant`) under the time, `rowStart + scareIcon + scareRowGap` in, `rowStart` from the end and bottom.
    It stays hidden until tapped so the list never spoils the movie.
    Screen readers hear the time and the type.
- **Browsing mid-movie:** opening another movie never touches the timer.
  Its screen is the idle Movie layout with the now-playing bar.
  While a movie plays or is paused, Watch Movie there opens `SwitchMovieSheet` first; once it has finished, or when nothing plays, Watch Movie goes straight to Ready.
  - `SwitchMovieSheet`: a `ConfirmSheet`: the heading "Stop the current movie?", the body "Warnings for <playing title> will stop, and this movie will start from 0:00." (no scare details), the safe choice "Keep current movie", and the other "Stop and watch this one".
    Switching ends the current session at once and opens Ready for the new movie.
