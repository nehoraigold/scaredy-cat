# Movie

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Movie:** `headerTop` below the top safe area, then `ScreenHeader` with the title, and `MovieDetails` when the movie has any: up to three start-aligned `detailLine` lines in `onSurfaceVariant` with no gap between them, year, runtime and age rating ("1979 · 1 h 57 min · Rated R"), then "Directed by …", then the genres ("Horror · Science Fiction").
  The rating is upper case ("Rated PG-13"), and "NR" reads "Not rated".
  At most 3 genres show, in the order sent, with the first letter of each word capitalized (#407).
  A missing detail (blank text, or a runtime under 1 minute) is left out, and a movie with none has no block and no gap.
  Screen readers hear each line once, with a comma for the dot.
  Idle only, never on the timer.
  When the movie has content labels, such as "gore", `ContentLabelTags` follows, `AppContentLabelLayout.top` below the details (or the title, if there are none).
  They look the same with spoiler-free on or off, because they say nothing about when or where, and a movie with none has no tags and no gap (#394).
  They too are idle only.
  What follows depends on the Spoiler-free setting (Settings › General, on by default; #422, #523), and whatever it hides is not read out by screen readers either.
  Then, after `headerBottom`, with spoiler-free off, the `ScareSummary`: one horizontal `DividedCard` of three equal cells (total, major, minor, derived from the scares), each `statVertical` above and below, its number in `statNumber` (white) over its label in `statLabel` (`onSurfaceVariant`) with `statGap`, one merged node for screen readers, and scaled down rather than broken at large text.
  With spoiler-free on, the `ScareLevelCard` takes its place, with no counts: an `AppCard` with one cell of the same layout, the level over "Scare level", which screen readers hear as one node ("Scare level: Moderate").
  The level counts every scare, whatever its type and whatever "Warn me about" says: **Tame** for 1–5, **Moderate** for 6–14, **Relentless** for 15 or more.
  After `stackGap`, the `PrimaryActionButton` "Watch Movie" with the Play glyph, then the hint in `hint` (`onSurfaceVariant`, centered) `hintTop` below it and `hintInset` in from each side.
  When the movie's cut is known, the cut note follows, laid out like the hint but in `onSurface`: "Scare times match this cut: Theatrical", with the cut's name as the data sends it.
  An unknown cut shows nothing: the app never says or assumes one (#407).
  The details and the cut note look the same with spoiler-free on or off, can't be tapped, and are idle only.
  Any warning cards follow (see "Warning cards" below), `stackGap` below and `stackGap` apart.
  Then, after `headingTop`, the section cards, `stackGap` apart: Summary when the movie has a description, then the scare list.
  Each is an `ExpandableSectionCard`: one `AppCard` holding one `ExpandableCardRow`, whose header is its heading (`sectionHeading`) and the chevron, at least `scareRowHeight` high, `rowStart` in from both sides, and at least `sm` from the top and bottom when it wraps at large text.
  Opening or closing one never scrolls the page, has no haptic and leaves the other as it was, and its state isn't saved.
  Screen readers hear one heading that is also a button with its expanded state.
  **Summary** (`MovieSummaryCard`) says what the movie is about, so the user can tell it's the right one (#365).
  It starts closed on every visit, with spoiler-free on or off, because the text is a premise and never a spoiler.
  Open, it shows the description as the data sends it under a full-width hairline: one start-aligned paragraph in `movieDescription` (`onSurfaceVariant`), `rowStart` in from the sides and `md` from the top and bottom.
  At most `AppMovieSummaryLayout.visibleLines` lines show at once, at any text size, and shorter text takes only its own height.
  Longer text scrolls inside the card with no scrollbar, so a swipe on it moves the text and not the page, and it fades out over up to one line at each edge that hides more (`ScrollEdgeFade`).
  Reopening it starts at the top, and screen readers hear the whole text as one node.
  A movie with no description, or a blank one, has no Summary and no gap, and Summary is idle only.
  The scare list (`ScareListCard`) has the heading "Jump scares", with no count.
  Under it, a `JumpScareTile` per scare in movie order, each below a full-width hairline.
  The list starts open with spoiler-free off and closed with it on, on every visit.
  Closing it also closes the descriptions opened in it.
  A movie with no scares can't be started, in either mode: the stats or level card, Watch Movie, the hint and the scare list are all left out, and `NoJumpScaresCard` (one `StatusCard` with the `checkCircle` glyph, "No jump scares. Sit back and enjoy the movie." and no action) follows the header after `headerBottom` (#307).
  Under it, a known cut reads "Checked for this cut: Theatrical", in the cut note's look, and then Summary follows after `stackGap` when the movie has a description.
  The screen scrolls behind the now-playing bar over a scroll-aware `BottomFade` (`ScrollAwareBottomFade`): the bar area (the bar, its gaps and the bottom inset, so just the inset while no bar shows) plus however much of the list is still below the screen, up to `bottomFadeHeight`.
  So it's full while plenty of list remains, shrinks and grows back with the scroll over the last `bottomFadeHeight`, and at the end (or on a list that fits) covers only the bar area, where the last row ends `screenEdge` clear of it.
  And the bar sits where the tab bar sits on the tabs.
  - `JumpScareTile`: an `ExpandableCardRow` `scareRowHeight` high counting the hairline above it (the mockup's rows are border-box), growing with text, `rowStart` in from both sides and `scareRowGap` between: the type's glyph at `scareIcon` (filled for major, an outline for minor and unknown; see Icons in the design system), the type label (`scareLead`, `onSurface`), the time (`scareMeta`, `onSurfaceVariant`, tabular figures, never wrapped), and the chevron.
    At large text the time moves under the type, and the row keeps at least `sm` above and below its text.
    A tap shows the description (`rowDetail`, `onSurfaceVariant`) under the type, `rowStart + scareIcon + scareRowGap` in, `rowStart` from the end and bottom.
    It stays hidden until tapped so the list never spoils the movie.
    With spoiler-free on there is no time, and nothing else differs (#498).
    Screen readers hear the type and the time ("Minor, 0:14:29"), or only the type with spoiler-free on.
- **Starting the timer:** Watch Movie starts it at once, running at 0:00:00, with no screen, sheet or OS prompt in between, except `SwitchMovieSheet` (#524).
  The hint under it is where the viewer is told to wait until the movie itself begins.
  The page cross-fades to the running timer over `fade`, with no slide (a cut with reduce-motion), and no now-playing bar shows for that movie meanwhile.
  A double tap starts it once and leaves it playing: the timer ignores touches for the first 300 ms.
  Screen readers hear "Timer started" once, because no new screen opens to tell them.
  Tapped too early, the viewer pauses, moves back to 0:00:00 and presses Play when the movie begins.
- **Warning cards** (`MovieWarningCards`, #524): what the viewer should know about warnings before they start, below Watch Movie so it never moves when a card appears.
  None of them stops Watch Movie from working, and the timer has none.
  They look the same with spoiler-free on or off, show while another movie plays or has finished too, and a movie with no scares has none.
  First, where the phone can't vibrate, a warning `StatusCard` with the `scareWarning` glyph and `HapticStatusMessage.unavailable`.
  Then at most one of these:
  - **Warnings off:** `NotificationStatusCard`, while background warnings are not asked for or denied, on every movie's page.
  - **Test offer:** `WarningTestOfferCard` (#188), only through `WarningTestOffer.isDue`: where background warnings arrive, once they're allowed, while no test has been answered and "Not now" was never tapped.
    "Test warnings" opens the warning test over the page; once it's answered (felt or not), no movie offers it again.
    "Not now" hides it at once and for good; if saving that fails, it stays hidden until the app restarts, with no error.

  Each visit reads the permission again, and until it's read neither of the two shows, with no gap or spinner.
- **Browsing mid-movie:** opening another movie never touches the timer.
  Its screen is the idle Movie layout with the now-playing bar.
  While a movie plays or is paused, Watch Movie there opens `SwitchMovieSheet` first; once it has finished, or when nothing plays, Watch Movie starts the timer.
  - `SwitchMovieSheet`: a `ConfirmSheet`: the heading "Stop the current movie?", the body "Warnings for <playing title> will stop, and this movie will start from 0:00." (no scare details), the safe choice "Keep current movie", and the other "Stop and watch this one".
    Switching ends the current session and starts the new movie's timer at once.
