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
  - `JumpScareTile`: a `CardRowInk` row `scareRowHeight` high counting the hairline above it (the mockup's rows are border-box), growing with text, `rowStart` in from both sides and `scareRowGap` between: the type's `scareWarning` glyph at `scareIcon`, the time (`scareTime`, white, tabular figures, never wrapped), the type label (`scareType`, `onSurfaceVariant`), and the `ExpandChevron`: the `expand` glyph at `expandIcon` in `chevron` (`collapse` while open; the mockups draw only `expand`).
    At large text the type moves under the time.
    A tap shows the description (`rowDetail`, `onSurfaceVariant`) under the time, `rowStart + scareIcon + scareRowGap` in, `rowStart` from the end and bottom: it grows down from its top and fades in (`RevealTransition`) while the chevron turns a half turn, all over `move` with `standard`, and a collapse runs it back; a tap mid-way turns it around from where it is (all instant with reduce-motion).
    The chevron turns 180°, not the spec's 90°, so it rests on the approved `expand` and `collapse` glyphs (T8 of #220); it stays hidden until tapped so the list never spoils the movie.
    Screen readers hear one button with its expanded state, the time and the type.
    The open, close, reveal and semantics come from `ExpandableCardRow`, which the warning test's Things to check rows share.
- **Browsing mid-movie:** opening another movie never touches the timer.
  Its screen is the idle Movie layout with the now-playing bar.
  While a movie plays or is paused, Watch Movie there opens `SwitchMovieSheet` first; once it has finished, or when nothing plays, Watch Movie goes straight to Ready.
  - `SwitchMovieSheet`: a modal bottom sheet over the `scrim`, floating `sheetEdge` from the sides and bottom of the screen (over the home indicator area, as in the mockup): a `RaisedSurface` with the `sheet` gradient, `AppElevation.sheet` (its shadow cast upward) and `sheet` radius on all four corners; Material draws no fill or shape (`sheetFill`).
    Inside, `sheetTop`, `sheetSide` and `sheetBottom` padding (which keeps the buttons clear of the home indicator) and `sheetGap` between blocks: the heading "Stop the current movie?" (`sheetHeading`, white, a semantic header), the body "Warnings for <playing title> will stop, and this movie will start from 0:00." (`sheetBody` in `sheetBody`, no scare details, `sheetBodyBottom` extra below), both `sheetTextInset` in from the sides, then the full-width `PrimaryActionButton` "Keep current movie" and `SecondaryActionButton` "Stop and watch this one".
    The safe choice has the accent, so a stray tap in the dark doesn't end the timer, and nothing is red because it isn't a warning.
    A scrim tap ("Dismiss"), a swipe down or Back counts as keep.
    Switching ends the current session at once and opens Ready for the new movie.
    No haptic or sound.
    It slides up while the scrim fades in, over `sheet` with `standard`, and leaves the same way with `exit` (T11 of #220); dragging and dismissing are Material's.
    It appears instantly with reduce-motion, and its content scrolls at large text with the buttons last.
