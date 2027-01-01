# Shared components

Part of the [design system](../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- `RaisedSurface`: an opaque gradient clipped to its radius, with a `SurfaceDepth`'s shadow outside it and its light line just inside the top edge, following the corners (`TopEdgeHighlightPainter`).
  No blur and no border.
- `AppCard`: the redesign's only card look, a `RaisedSurface` with the `card` gradient, `AppElevation.card` and `raisedCard` corners, clipping its content.
- `DividedCard`: a list is one `AppCard`, never a card per row.
  Its children stack vertically, with `hairline` lines from a start indent to the end edge, or share the width equally, with full-height lines between them.
  Each line adds 1 dp to the card, as the mockups' CSS borders do, and never takes it from a row.
- `CardRowInk`: makes a row in a card one silent tap target over its whole box: no sound, haptic or splash, only the `rowPressed` fill while pressed (the mockups don't draw a pressed row, so it reuses the selected tab's fill), fading in and out over `quick` with `standard` (T9 of #220).
- `ExpandableCardRow`: a `CardRowInk` row that starts closed and shows its body under it when tapped.
  At its end is the `ExpandChevron`: the `expand` glyph at `expandIcon` in `chevron` (`collapse` while open; the mockups draw only `expand`).
  The body grows down from its top and fades in (`RevealTransition`) while the chevron turns a half turn, all over `move` with `standard`, and a collapse runs it back; a tap mid-way turns it around from where it is (all instant with reduce-motion).
  The chevron turns 180°, not the spec's 90°, so it rests on the approved `expand` and `collapse` glyphs (T8 of #220).
  Once open, the screen scrolls only as far as needed to bring the whole row into view.
  Screen readers hear one button with its expanded state and the label its screen gives it.
  A screen can opt in to a row that starts open (with no scroll), never scrolls the screen when opened, or is also heard as a heading (#422).
- Pressed states: every pressed fill is drawn by `PressedFill`, which fades it in and out over `quick` with `standard` and cuts under reduce-motion.
  Nothing scales, and nothing ripples.
  Material's own ink highlight and button press overlay are switched off (`noInkHighlight`).
- `GlassSurface`: clipped to its radius, it blurs the content scrolling behind it (`glassBlurSigma`, one shared blur pass for the bottom bar) and then saturates it (`glassSaturation`), as the mockups' CSS does, paints a top-to-bottom glass tint (`plain` or `accent`), the tint's 1 dp edge all round, `AppElevation.glass`'s highlight just inside the top edge that follows the corners (`TopEdgeHighlightPainter`), and its shadow outside the shape.
  Content inside a glass surface pads from inside its edge, as CSS pads inside a border.
  When the platform asks for more contrast (iOS Increase Contrast, Android high-contrast text) it paints the tint's solid twin with no blur, since Flutter has no "reduce transparency" flag.
  Given `onTap`, the whole shape is one silent tap target with no splash, pressed `surfaceHigh` in the shape, fading over `quick`.
  It knows nothing about what it holds.
- `GlassFade`: fades the glass below it by fading each of its layers: the shadow, the strength of the blur and the saturation, and the tint with what it holds.
  Glass never fades under an `Opacity` or a `FadeTransition`, which drop its blur until the fade ends and then pop it back (#546).
- `GlassIconButton`: a round `GlassSurface`, `dock` wide and high by default (`backButton` in `ScreenHeader`), with one white (`onSurface`) glyph, and a button label for screen readers.
  Its glyph can fade on its own while the glass stays.
  The search button beside the tab bar is one button with two roles, "Search movies" and "Close search", and draws only the Close glyph: the search glyph moves between it and the field, so the bar draws that one.
- `GlyphIcon`: one `AppGlyph` at a given size (`dockIcon` by default), scaled from the glyph's own view box.
  Redesigned widgets draw the redesign's own glyphs from the mockups' SVG paths, never Material icons.
  Each glyph is named where it's used.
  Movies, More, Play and Pause are filled, and every other glyph is stroked with round caps.
  A tab's glyph doesn't change when it is selected.
- `ScreenHeader`: the top of Movie, the timer, each Settings area and About.
  A `backButton` round glass button with the Back glyph, labeled with the platform's "Back" and popping like system Back (once only, even for two taps in one frame), then `headerGap`, then the title in `headlineLarge`, start-aligned and announced as a heading, with `titleVertical` above and below; it wraps between words and scales down until its longest word fits, and the timer limits it to `titleMaxLines` lines, ellipsized, at every screen and text size, and grows it no further than `titleMaxTextScale`.
  When the movie has details, `MovieDetails` follows after `detailTop`.
  An optional widget sits below the details, in line with the title; only Movie uses it, for `ContentLabelTags`.
  An optional trailing widget sits after the title, `headerGap` from it and top-aligned with Back; it fades in and out, and without one the title keeps the full width.
  Only the timer uses it, for a `backButton` square kept empty under the "…" menu.
  A `wrapTitle` builder can wrap the title, as the timer's `EndFadeMask` does.
- `DockedActionsFrame`: the frame of a pushed screen whose buttons float over its content, used by the warning test and the walkthrough.
  On the `ScreenBackground`, a header and content scroll together, `headerTop` below the top safe area and `screenEdge` from the sides, under a full-height `BottomFade`.
  The buttons sit in `FloatingBottomBar`, `dockEdge` from the sides, and never move while the content scrolls.
  At the end of the scroll, the content ends `screenEdge` clear of the buttons.
  It has no now-playing bar.
- `SkipButton`: moves the timer back or forward by the seconds in it, with no surface behind it.
  It is a `skipButton` target with a `SkipArrow` in the middle: the `skipBack` (counterclockwise) or `skipForward` (clockwise) glyph at `skipGlyph`, and inside it the number in `skipAmount`, with no unit.
  The number is centered on the arc and scales down to stay inside `skipNumberIn`, so it grows less than the text setting.
  Arrow and number are white (`onSurface`), or `AppTimerColors.skipDisabled` when disabled.
  `SkipHintDots`, three `skipHintDot` dots in `onSurfaceVariant`, `xs` apart, sit centered `xs` above the target's bottom edge and mark it as holdable; they never dim or animate, and don't move the arrow.
  Pressed, a `surfaceHigh` circle the size of the target fades in over `quick`, `kPressTimeout` (100 ms) into the press, because a tap and a hold share the target; a disabled one shows none.
  A long press calls `onHold`, also while a tap is disabled, and the `HoldSlide` it returns then follows that finger until it lifts.
  Screen readers hear one button, such as "Back 5 seconds" or "Forward 5 seconds", with the long-press hint "change skip amount" and an action of the same name, because iOS ignores the hint; a disabled one keeps both.
- `StepPicker`: chooses the seconds in one `SkipButton`, floating `sm` above it and centered on it.
  A `capsule` `RaisedSurface` with the `sheet` gradient and `AppElevation.sheet`, `xs` inside its edge, holds three round `skipOption` options: 30, 15 and 5 from top to bottom, so the smallest is nearest the thumb.
  Each option is the button's `SkipArrow` at `skipOptionGlyph` with its number in `skipOptionAmount`, and no dots; the current one is `onPrimary` on a `primary` circle, the others `onSurface`.
  Its `StepPickerSize` is compact when the height inside the safe areas is under `compactPickerHeight`, at any width or text size: `compactSkipOption` options with `compactSkipOptionGlyph` arrows, and nothing else changes.
  Pressed by a second finger, an option only gets a `rowPressed` circle, which fades in over `quick`.
  Marked, under the pressing or sliding finger, an option also grows by `skipOptionGrowth` with a `secondary` ring, `skipOptionRing` wide before it grows, just outside its circle.
  It's opaque (the `sheet` gradient, or `primary` for the current one), drawn over its neighbors and past the capsule's edge, and nothing else moves.
  Growing, shrinking, the ring and the fill run together over `quick` with `standard`, continue from the current size when the finger turns back, and cut under reduce-motion.
  The marked option stays marked while the picker leaves, and screen readers don't hear the mark.
  Screen readers hear a radio group, "Skip back by" or "Skip forward by", with "30 seconds", "15 seconds" and "5 seconds" and the current one checked; it takes focus when it opens and has a dismiss action.
- `GlassCapsuleLabel`: one line of `capsuleLabel` in white that scales down rather than grow past its room, used by `EndMovieMenuButton`.
- `EndMovieMenuButton`: the timer header's menu.
  Closed, a `backButton` round glass button with the More glyph (three dots), heard as "More options".
  Open, the same glass widens from its end to `endMovieMenuWidth` by `backButton`, labeled "End movie" (`md` inside at the sides, scaling down at large text), heard as "End movie" with a dismiss action that closes it.
  The width moves over `move` on `standard`, and the dots and label cross-fade over `fade`.
  `endMovieMenuWidth`, and the `menuTitleFade` below, are in `AppTimerLayout`.
- `EndFadeMask`: fades the end of the timer's title while the menu is open.
  The title is hidden for the `endMovieMenuWidth − backButton − headerGap` the capsule covers, and fades over `menuTitleFade` before that.
  The mask slides with the menu's width, and the title's layout never changes.
- `PrimaryActionButton`: the one full-width call to action, a `capsule` `RaisedSurface` with the `primaryButton` gradient and `AppElevation.button`, at least `actionButton` high, a white `button` label and an optional glyph at `buttonIcon` with `buttonIconGap` before the label.
  Pressed, a `primaryPressed` fill fades in over the gradient over `quick`, with no ripple.
  A disabled one keeps the plain Material disabled look, with no shadow.
- `SecondaryActionButton`: a full-width `capsule`, `secondaryFill` with a 1 dp `secondaryEdge`, a white label and an optional glyph at `secondaryButtonIcon` with `buttonIconGap` before the label (it dims with the label when disabled).
  Its `SecondaryActionSize` sets a minimum height and label: `regular` (`actionButton`, `button`) below a primary, as on the Switch movie sheet; `inCard` (`secondaryActionInCard`, `secondaryButton`) inside a `StatusCard`.
  Pressed, a `secondaryPressed` fill fades in over `quick`, with no ripple.
  Never `accent` text on `background`.
- `TextActionButton`: a full-width, text-weight action with no fill or edge, such as `WarningTestOfferCard`'s "Not now": a centered `textAction` label in `secondary`, at least `textAction` (44) high, which is iOS's minimum target, so it doesn't pad to Material's 48.
  Silent, and it grows with large text.
- `StatusCard`: an `AppCard` with `statusCardPadding` inside and `statusCardGap` between the message and its optional action.
  The message is a `statusCardIcon` glyph, top-aligned, then `statusCardGap`, then the words in `statusMessage`.
  A normal state draws the glyph in `secondary` and the words in `onSurface`; a warning draws both in `error`, so color is never the only signal.
  Every state has a glyph and words.
  The content (not the card) is a live region.
  On a state change, changed words cross-fade over `fade` and the action fades in or out on its own, both top-aligned so the message never shifts vertically, and an unchanged message stays still while only the buttons leave.
  The card slides to its new height over `move` with `standard`, growing and shrinking, so the cards below move with it.
  All of it is instant with reduce-motion.
  This replaces T12 of the #220 motion spec for status cards (owner, PR #257).
- `NotificationStatusCard`: a `StatusCard` for background warnings that are off (#141).
  Its glyph is `bell` when not asked, and `scareWarning` (warning) when denied.
  Not asked shows an `inCard` `SecondaryActionButton` "Turn on background warnings", the only way the OS permission prompt appears.
  Denied is the warning, and it is also the one-time notice: no snackbar or dialog.
  There is no card once they're allowed, while the permission is read, or on the web and desktop, which have no background warnings.
- `WarningTestOfferCard` (#188): a `StatusCard` with the `vibrate` glyph and "Make sure you will feel warnings with your phone locked.", whose action is an `inCard` `SecondaryActionButton` "Test warnings" then, `xs` below, a `TextActionButton` "Not now".
  When it shows is in [movie](screens/movie.md).
- `ContentLabelTags`: a movie's content labels as wrapping tags, one per category in an order the app fixes, two rows at most.
  - **Tag** (`ContentLabelTag`): one line of lowercase text in `contentLabel` (`secondary`) on `contentLabelFill`, with `AppRadius.contentLabel` corners.
    Its spacing, inside and between tags, is in `AppContentLabelLayout`.
    A name wider than the row scales down to fit.
  - **More than two rows:** tags are dropped from the end until a "…" tag fits on row 2.
    Then the whole block is one tap target that opens `ContentLabelSheet`, and only the "…" tag shows the pressed fill (`rowPressed`).
    When every tag fits, nothing is tappable.
  - **Screen readers** hear one node, "Contains: gore, …", with every name, including the ones that don't fit.
    With "…" it's a button with the hint "Show all labels".
  - A movie with no labels shows and says nothing: never "No gore".
- `ContentLabelSheet`: a `SheetShell` with the heading "This movie contains", every tag with no row limit, and a `SecondaryActionButton` "Close".
  Screen readers hear the tags as one node.
- `SheetShell`: the surface, padding and motion of every bottom sheet, with a heading, a body and full-width actions.
  `ConfirmSheet` below describes them.
  Its spacing is in `AppSheetLayout`.
  A sheet can change its `gap` between blocks, its `bodyBottom` extra below the body and its `textInset`: `SortFilterSheet` has `lg`, 0 and 0.
- `SelectableCapsule`: the look that a `ChoicePillGroup`'s pills and the `SortFilterButton` share: a `capsule` as wide as its content and at least `choicePill` high, with a 1 dp edge, `md` inside at the sides, and an optional glyph at `choiceGlyph` with `sm` before the `selectorLabel` label.
  Plain, it is `secondaryFill` with a `secondaryEdge` and white text; selected, its fill and edge are `primary` and its glyph and label `onPrimary`, fading over `quick`.
  Pressed, a `secondaryPressed` fill fades in over `quick`, with no ripple, haptic or sound.
- `ChoicePillGroup`: one choice out of several, for when they don't fit side by side in a `ChoiceSelector`: a title in `sheetBody`, `rowGap`, then `SelectableCapsule` pills that wrap with `sm` between them.
  The selected pill has the `check` glyph, so it never relies on color.
  Screen readers hear one radio group with the title as its name, and a radio button per pill.
- `SortFilterButton`: a `SelectableCapsule` "Sort & filter" with the `sortFilter` glyph, selected while a sort or a decade is applied.
  Screen readers hear "Sort and filter", with what is applied as its value.
- `SortFilterSheet`: a `SheetShell` with the heading "Sort and filter", the `ChoicePillGroup`s "Sort by" and "Released", a `PrimaryActionButton` "Show N movies" (a live region, so a changed count is announced) and a `TextActionButton` "Reset".
- `ConfirmSheet`: the one `SheetShell` for every sheet that asks to confirm, so they can't drift apart.
  A modal bottom sheet over the `scrim`, floating `sheetEdge` from the sides and bottom of the screen (over the home indicator area, as in the mockup): a `RaisedSurface` with the `sheet` gradient, `AppElevation.sheet` (its shadow cast upward) and `sheet` radius on all four corners; Material draws no fill or shape (`sheetFill`).
  Inside, `sheetTop`, `sheetSide` and `sheetBottom` padding (which keeps the buttons clear of the home indicator) and `sheetGap` between blocks: the heading (`sheetHeading`, white, a semantic header), the body (`sheetBody` in `sheetBody`, `sheetBodyBottom` extra below), both `sheetTextInset` in from the sides, then the safe choice as the full-width `PrimaryActionButton` and the other as the `SecondaryActionButton`.
  The safe choice has the accent, so a stray tap in the dark doesn't end the timer, and nothing is red because it isn't a warning.
  A scrim tap ("Dismiss"), a swipe down or Back counts as the safe choice.
  No haptic or sound.
  It slides up while the scrim fades in, over `sheet` with `standard`, and leaves the same way with `exit` (T11 of #220); dragging and dismissing are Material's.
  The scrim follows a change of look while the sheet is open (`SheetRoute`).
  It appears instantly with reduce-motion, and its content scrolls at large text with the buttons last.
- **Loading, error, empty:** `StatusView`: the state's cat at `logoStatus` (peeking, frustrated or confused), `statusGap`, the title in `statusTitle` (`onSurface`), `statusDetailGap`, the detail in `statusDetail` (`onSurfaceVariant`), and for errors `statusGap` then a "Try again" `PrimaryActionButton`.
  Loading and error are centered; the Movies empty state is top-aligned with the cat `AppNoMoviesLayout.top` below the header, and has no cat while the keyboard is up (see [Movies](screens/movies.md)).
  It scrolls when the text is too large to fit.
  Loading has no spinner: the peeking cat and "Loading movies" with stepping dots replace it (D3 of #266).
  The first frame shows `Loading movies...`, then the dots go 0 → 1 → 2 → 3 and around, one step every `AppMotion.dotStep` (1 s), each step a cut.
  A hidden dot is see-through, not removed, so the words never shift.
  Under reduce motion the dots stay at `...`.
  Screen readers hear "Loading movies" once, never each step.
  The text alone carries the meaning.
