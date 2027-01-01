# Movies

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Movies:** `headerTop` below the top safe area, then `AppHeader` (the normal cat at `logoMark`, a `logoGap`, then the app name in `displaySmall`, mixed case with `Cat` in `tertiary`, on one line, scaled down rather than broken mid-word at large text).
  Then the sentence-case section heading with `headingTop` above, `headingBottom` below and `headingInset` at the start, and one `DividedCard` holding a `MovieRow` per movie, with hairlines indented `rowStart`.
  A `MovieRow` is a `CardRowInk` at least `movieRowMinHeight` high, `rowStart` and `rowEnd` inside, holding the title (`rowTitle`, white) over "year · N jump scares" (`rowDetail`, `onSurfaceVariant`) with `rowTextGap`, then after `rowGap` the `rowChevron` glyph in `chevron`.
  It keeps `rowVertical` above and below its text, so a row whose text outgrows `movieRowMinHeight` grows with that space.
  A movie with no scares reads "No jump scares", with Spoiler-free on or off.
  With Spoiler-free on, every other movie shows its scare level in the count's place ("1979 · Moderate"), with the Movie page's levels and words (#469).
  Screen readers hear one button per row, with exactly the title, year and count or level that are visible; the chevron isn't read.
  No posters until #73.
  Its tab has the Movies glyph.
  The list scrolls behind the bottom bar and ends `screenEdge` plus the bottom inset clear of the edge.
  - **Sort and filter** (#364): the `SortFilterButton` sits at the end of the heading's row, and below the heading when large text leaves no room.
    It opens `SortFilterSheet`; a tap on a pill applies at once behind the open sheet, and closing the sheet in any way keeps the choice.
    "Sort by" offers Default (the order the data arrives in), A to Z (ignoring case, punctuation and a leading "The", "A" or "An"), Newest first (no year last) and Fewest scares; ties go A to Z.
    "Released" offers Any time, then only the decades in the list, newest first; a movie with no year shows only under Any time.
    With a sort or a decade applied, the button is filled and a summary line ("2010s · Fewest scares", `rowDetail` in `onSurfaceVariant`) sits `sm` below the heading's row; with a decade, the heading reads "Movies" instead of "All movies".
    Each change returns the list to the top with no animation.
    With Spoiler-free on, Fewest scares is neither offered, applied nor named anywhere, and a chosen one returns when Spoiler-free is turned off.
    The choice applies to search results too, and lasts across tabs, screens and searches until the app closes; it is never saved.
    A decade that a refresh removes goes back to Any time.
    Opening the sheet during search closes the keyboard and keeps the search.
    When a search has no match in the chosen decade, the empty state reads "No movie from the 1970s matches." and has a `SecondaryActionButton` "Search all years", which sets Any time.
    The loading and error views have no button.
  - **Search:** a round glass "Search movies" `GlassIconButton` sits beside the tab bar on every tab, so the bar keeps one width.
    The "Search movies" button has the Search glyph.
    On Settings it also has the screen-reader hint "Opens the Movies tab".
    Tapping it selects Movies (if another tab shows) and, in the same frame, starts to open the bottom bar (`MovieSearchDock`) into search.
    Open, it is a glass capsule `MovieSearchField` (`dock` high, `searchFieldPadding` at the ends, a white search glyph, a `searchFieldGap`, then `searchInput` text in white with the hint "Search movies" in `onSurfaceVariant`, focused at once so the keyboard opens) in the tab bar's place, and the same round button, now "Close search" with the Close glyph, above the keyboard.
    The now-playing bar and tabs are gone until search closes.
    Opening and closing are one motion over `move` with `standard`, both ways: the search glyph glides between the button and its place in the field, unrolling the field behind it, and the field pushes the tab bar away by clipping it, never squeezing the tabs (#546).
    The button never moves, and its Close glyph, the field, the field's text, and the tab bar with the now-playing bar fade over the parts of the motion in `AppSearchMotion`.
    The row stays against the bottom of the bar throughout, so only the keyboard moves it up or down.
    A tap mid-motion turns it around from where it is, and what a tap does follows the search state at once.
    What is leaving takes no taps and leaves semantics at once, and a field reopened while the last one leaves is new: empty and focused.
    Under reduce-motion it is a cut.
    Typing filters the list by title as before; no match shows the confused-cat empty state.
    While the keyboard is up, the empty state (also with no movies at all) drops the cat and starts with its title `AppNoMoviesLayout.topKeyboardUp` below the header, so "Search all years" stays in view; at large text it scrolls (#481).
    It switches at once in both directions, with no animation, and "up" means the keyboard takes any space, so a hardware keyboard changes nothing.
    With the keyboard down, the cat sits `AppNoMoviesLayout.top` below the header.
    Close, or system Back, closes search and clears the query, and leaves Movies selected, never the tab search was opened from.
    Search stays open, with its query, while a movie opened from the results is on screen.
  - **Refresh** (backend builds only; D1 and D2 of #266): the loaded list can be pulled down (bouncing overscroll on both platforms) to download the list again, and only there, never on the loading or error views.
    Pulling shows the `refresh` glyph at `refreshIcon`, centered in the opened space over the fixed page background, fading in with the pull in `onSurfaceVariant`; past `refreshTrigger` it is full `secondary` (armed); on release the list stays held down by `refreshHold` while the arrow turns clockwise once per `refreshTurn`, for at least `refreshTurn`, then slides back over `move` with `standard` (instant, and the arrow still, under reduce-motion).
    The glyph is an open circle of 300° with its arrowhead at the top, pointing clockwise.
    No words, haptic or sound.
    A success swaps in the new list at once; a pull during an automatic download joins it.
    Screen readers hear "Release to update", "Updating movies" and "Movies updated", and the list has the custom action "Update movie list", which does the same.
    A failed refresh shows `TopNotice`, floating over the page `lg` below the top safe area and `screenEdge` from the sides: a plain `GlassSurface` with `raisedCard` corners and at least `noticeMinHeight`, holding a `StatusMessageRow` warning (the `scareWarning` glyph and the words in `error`): the failure's `MovieLoadFailureMessage` title, then "Showing movies last saved on <date>" (day and short month in the device's locale, the year only when it isn't this year).
    It shows after every failed pull, and after a failed automatic download only when the saved list is 24 hours old or more; only on the Movies tab, once, the next time that tab is on screen (never over a movie's page, the timer or another tab).
    It fades in while dropping `rise` and fades out over `fade` (instant under reduce-motion), stays `noticeDuration`, restarts on a new failure, and goes on a tap or a swipe up past `noticeSwipeDismiss`; with a screen reader on it stays until dismissed.
    It is one live-region button, "Dismiss: <text>", with no action button: a pull is the retry.
