# Shared components

Part of the [design system](../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- `RaisedSurface`: an opaque gradient clipped to its radius, with a `SurfaceDepth`'s shadow outside it and its light line just inside the top edge, following the corners (`TopEdgeHighlightPainter`).
  No blur and no border.
- `AppCard`: the redesign's only card look, a `RaisedSurface` with the `card` gradient, `AppElevation.card` and `raisedCard` corners, clipping its content.
- `DividedCard`: a list is one `AppCard`, never a card per row.
  Its children stack vertically, with `hairline` lines from a start indent to the end edge, or share the width equally, with full-height lines between them.
  Each line adds 1 dp to the card, as the mockups' CSS borders do, and never takes it from a row.
- `CardRowInk`: makes a row in a card one silent tap target over its whole box: no sound, haptic or splash, only the `rowPressed` fill while pressed (the mockups don't draw a pressed row, so it reuses the selected tab's fill), fading in and out over `quick` with `standard` (T9 of #220).
- Pressed states: every pressed fill is drawn by `PressedFill`, which fades it in and out over `quick` with `standard` and cuts under reduce-motion.
  Nothing scales, and nothing ripples.
  Material's own ink highlight and button press overlay are switched off (`noInkHighlight`).
- `GlassSurface`: clipped to its radius, it blurs the content scrolling behind it (`glassBlurSigma`, one shared blur pass for the bottom bar) and then saturates it (`glassSaturation`), as the mockups' CSS does, paints a top-to-bottom glass tint (`plain` or `accent`), the tint's 1 dp edge all round, `AppElevation.glass`'s highlight just inside the top edge that follows the corners (`TopEdgeHighlightPainter`), and its shadow outside the shape.
  Content inside a glass surface pads from inside its edge, as CSS pads inside a border.
  When the platform asks for more contrast (iOS Increase Contrast, Android high-contrast text) it paints the tint's solid twin with no blur, since Flutter has no "reduce transparency" flag.
  Given `onTap`, the whole shape is one silent tap target with no splash, pressed `surfaceHigh` in the shape, fading over `quick`.
  It knows nothing about what it holds.
- `GlassIconButton`: a round `GlassSurface`, `dock` wide and high by default (`backButton` in `ScreenHeader`), with one white (`onSurface`) glyph, and a button label for screen readers.
- `GlyphIcon`: one `AppGlyph` at a given size (`dockIcon` by default), scaled from the glyph's own view box.
  Redesigned widgets draw the redesign's own glyphs (Movies, Settings sliders, About, Search, Close, Back, More (three dots), Play, the 9×15 `rowChevron` at the end of a Movies row, a scare row's `expand` and `collapse`, `scareWarning`, Ready's `checkCircle`, `bell` and `vibrate`, the Settings menu's `eyeOff`, `moon` and `wrench` (an open-end wrench at 45°, head at the top right), and the pull-to-refresh `refresh`, an open circle of 300° with its arrowhead at the top pointing clockwise) from the mockups' SVG paths, never Material icons.
  Movies, More and Play are filled, the others stroked with round caps; a tab's glyph doesn't change when it is selected.
- `ScreenHeader`: the top of Movie, Ready, the timer, each Settings area and About.
  A `backButton` round glass button with the Back glyph, labeled with the platform's "Back" and popping like system Back (once only, even for two taps in one frame), then `headerGap`, then the title in `headlineLarge`, start-aligned and announced as a heading, with `titleVertical` above and below; it wraps between words and scales down until its longest word fits, and the timer limits it to 2 lines (1 at large text), ellipsized.
  When the movie has details, `MovieDetails` follows after `detailTop`.
  An optional trailing widget sits after the title, `headerGap` from it and top-aligned with Back; it fades in and out, and without one the title keeps the full width.
  Only the timer uses it, for a `backButton` square kept empty under the "…" menu.
  A `wrapTitle` builder can wrap the title, as the timer's `EndFadeMask` does.
- `GlassCapsuleButton`: the plain `GlassSurface` capsule used by `AdjustTimeButton`, with one button label for screen readers.
  Its label is a `GlassCapsuleLabel`: one line of `adjustLabel` in white (`onSurfaceVariant` when disabled) that scales down rather than grow past its room.
  `EndMovieMenuButton` uses the same label.
- `EndMovieMenuButton`: the timer header's menu.
  Closed, a `backButton` round glass button with the More glyph (three dots), heard as "More options".
  Open, the same glass widens from its end to `endMovieMenuWidth` by `backButton`, labeled "End movie" (`md` inside at the sides, scaling down at large text), heard as "End movie" with a dismiss action that closes it.
  The width moves over `move` on `standard`, and the dots and label cross-fade over `fade`.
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
- `TextActionButton`: a full-width, text-weight action with no fill or edge, such as Ready's "Not now": a centered `textAction` label in `secondary`, at least `textAction` (44) high, which is iOS's minimum target, so it doesn't pad to Material's 48.
  Silent, and it grows with large text.
- **Loading, error, empty:** `StatusView`: the state's cat at `logoStatus` (peeking, frustrated or confused), `statusGap`, the title in `statusTitle` (`onSurface`), `statusDetailGap`, the detail in `statusDetail` (`onSurfaceVariant`), and for errors `statusGap` then a "Try again" `PrimaryActionButton`.
  Loading and error are centered; the Movies empty state is top-aligned with the cat `statusTop` below the header.
  It scrolls when the text is too large to fit.
  Loading has no spinner: the peeking cat and "Loading movies" with stepping dots replace it (D3 of #266).
  The first frame shows `Loading movies...`, then the dots go 0 → 1 → 2 → 3 and around, one step every `AppMotion.dotStep` (1 s), each step a cut.
  A hidden dot is see-through, not removed, so the words never shift.
  Under reduce motion the dots stay at `...`.
  Screen readers hear "Loading movies" once, never each step.
  The text alone carries the meaning.
