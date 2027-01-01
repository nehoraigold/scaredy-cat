# Timer

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Timer (playing, paused, finished):** on `timerBackground`, padded `headerTop` below the top safe area and `timerBottom` above the bottom safe area.
  The header, the ring, the description and the bottom block keep `screenEdge` at the sides, but the space the ring is in spans the screen, so the dot's halo and grab circle have room.
  The `ScreenHeader` is pinned at the top and the bottom block at the bottom; they never scroll, at any text size.
  Between them, `MovieTimerDial` holds the ring, with the next scare's type inside it and its description in the space under it.
  The ring is centered and as large as fits up to `timerRing`, while leaving `md` above it and, below it, room for `descriptionLines` lines of description at the user's text size with `xs` above and below.
  On a small screen it gets smaller, and moves up from the center, only as far as that needs.
  Its size and place depend only on the screen, the text size and how many lines the title takes, never on the scare or the Spoiler-free setting, so it doesn't move mid-movie or hint at a hidden description.
  The `TimerRing` has a `timerRingStroke` track in `AppTimerColors.track` at `timerRingRadius`, the `timerRing` gradient arc clockwise from 12 o'clock with round caps (none at 0%), and a dot at its tip, `dot` orange, or `dotImminent` lilac while the countdown is imminent.
  A dot that can be dragged is a knob: `knobRadius` with a white `knobRim` centered on its edge.
  A finished movie, and one with no runtime while spoiler-free is on, keep the plain `timerDotRadius` dot, which can't be dragged.
  A smaller ring scales its radius, stroke, dot and readout box together, like an SVG view box; at `timerRingMin` it stops shrinking, the space above it gives way when that alone makes it fit, and otherwise only that space scrolls: the ring together with what's under it.
  Inside, centered in the `timerReadout` box, the readout (system-font text in `AppTimerTypography`), with no gaps except around the finished check: the label in `timerLabel` (`onSurfaceVariant`, sentence case: "Next scare in" ("Next major scare in" under Major only), "Paused", "No more warnings", "The movie is over"; "Jump scare now" in `error` at w600), the time to the next scare in `countdown` (`mm:ss`) or `countdownLong` (`h:mm:ss`), white or `error`, and the `ElapsedLine` ("Elapsed " in `elapsed` `onSurfaceVariant`, then the `h:mm:ss` time in w600 white with tabular figures).
  The label and elapsed line stay one line each and the number gives up height first, all scaling down rather than clipping, so at large text on a small ring they may render below the text scale.
  Screen readers hear the ring as "Movie progress" with its percent and, with spoiler-free off, how many scares are left in place of the marks: "30%, 19 jump scares ahead", "no jump scares ahead", or "major jump scares" under Major only; a change isn't announced.
  They can also adjust it while playing or paused: increase and decrease move the timer 5 minutes, stop at 0:00:00 and announce "Moved to h:mm:ss", with no haptic.
  The warnings follow the same rules as the skip arrows, which fine-tune the time.
  Decrease isn't offered at 0:00:00.
  With a runtime, increase isn't offered when it would reach the end, so one swipe can't finish the movie; without one, it stops at the last scare and isn't offered from there.
  A finished movie offers neither, and nor does a movie with no runtime while spoiler-free is on, because the ring's end would show when its last scare is.
  **The next scare's details** are those of the scare the countdown runs to, and show while playing, paused and on "Jump scare now".
  Its type is inside the ring, in both spoiler-free modes: `TimerScareType`, a `typeBox` centered horizontally, `xs` above the readout box.
  It holds the glyph at `timerScareIcon`, the outline for minor and the filled one for major (see Icons in the design system), and `sm` beside it the word "Minor" or "Major" in `scareLead` and `onSurface`.
  The box doesn't scale with the ring or the text; what's in it scales down rather than clip, so at large text it renders below the text scale.
  An unknown type shows nothing, and the readout never moves for the type.
  Its description is under the ring, only with spoiler-free off: `NextScareDetails`, centered between the `screenEdge`s and between the ring and the bottom block with at least `xs` above and below, in `AppTimerTypography.scareDescription` and `AppSurfaceColors.scareDescription`.
  A blank description is left out.
  A description too long for the space under the ring starts `xs` below the ring, and the two scroll together.
  While there's content below the bottom edge of that space, a `detailsFade` high `BottomFade` covers the edge; it's gone once scrolled to the end, takes no touches and has no semantics.
  "No more warnings" and the finished state show no type and no description.
  The type, the description and the fade change as cuts, and a change of the Spoiler-free setting applies to a running timer at once.
  Screen readers hear the ring's progress, "Minor scare" or "Major scare", the label, the countdown, the elapsed time, then the description; the type and the description aren't announced when they change, and a hidden description is not in the semantics tree.
  `typeBox`, `timerScareIcon`, `descriptionLines`, `titleMaxLines`, `titleMaxTextScale`, `detailsFade`, `timerBottom` and the sizes of the ring, the readout, the finished check, `PlaybackControl`, the skip arrows and their `StepPicker` are in `AppTimerLayout`.
  The title keeps at most `titleMaxLines` lines, ellipsized, at every screen and text size.
  It grows no further than `titleMaxTextScale`, its normal size, so a long title fits and the description keeps its room at large text; smaller text still makes it smaller.
  The bottom block is one row within thumb reach, at any text size: a back `SkipButton`, the round `PlaybackControl` and a forward `SkipButton`.
  `PlaybackControl` is centered: an 88 `playbackControl` circle, a `RaisedSurface` with the `primaryButton` gradient and `AppElevation.button`, and the white Pause or Play glyph at `playbackControlIcon`.
  Each arrow is centered in the space on its side, at least `sm` from `PlaybackControl` as drawn, and moves the timer by the seconds in it, 5 until the viewer changes it.
  Three dots under each arrow show that it can be held (see "Choosing how far an arrow moves").
  The back arrow is disabled at 0:00.
  The forward arrow is disabled only at the last scare of a movie with no runtime; a movie with a runtime keeps it enabled to its end, where the finished state replaces the row.
  A forward tap that would pass the runtime moves the timer to the runtime exactly, which starts the finished state.
  The arrows make no sound and give one light haptic per tap (none when disabled), and each tap announces "Moved to h:mm:ss".
  Screen readers hear the row as back, play/pause, forward.
  When a scare is under 10 seconds away the countdown turns `error` and the label reads "Jump scare now"; after the last scare the label reads "No more warnings" and the number goes away.
  The countdown reads `mm:ss` under an hour and `h:mm:ss` above, and scales down rather than clip.
  The ring runs from 0:00:00 to the movie's runtime when the movie data has one, so it reaches 100% exactly when the finished state starts.
  A movie with no runtime keeps the ring running to the last jump scare.
  In both cases the value is clamped to 0-100%.
  With spoiler-free off, a mark crosses the ring where each scare that warns falls, passed or ahead, in every state; the ring has no total-time label.
  A mark is a straight, flat-ended line along the radius, centered on the track and in `AppTimerColors.mark`: `majorMark` for major and unknown types, which reaches past both sides of the track, and the shorter, thinner `minorMark` for minor, which stays inside it (`AppTimerLayout`).
  Marks scale with the ring, sit above the arc and below the dot, and are never grouped: close ones join or read as a double tick.
  Under Major only, minor scares have no mark.
  The last scare of a movie with no runtime is marked at 12 o'clock.
  Marks can't be tapped, never animate, and appear and go at once with the Spoiler-free and "Warn me about" settings.
  With spoiler-free on, or until the saved choice is read, the ring never shows where a scare falls or how many are left.
  The now-playing bar's ring and the warning test's ring have no marks.
  The scare list is hidden while the timer runs.
  Screen readers hear the countdown in words ("42 seconds to the next scare"), and only label changes are announced.
  Finished starts when elapsed time reaches the movie's runtime; a movie with no runtime in its data has no finished state.
  Finished shows the `checkCircle` glyph in `accent` at `statusIcon` under the label instead of the number, with an `md` gap above and below it that shrinks first when space is short (then the text scales down, and the glyph keeps its size), a full ring with the orange dot at 12 o'clock, and replaces the whole bottom block (the arrows and the control) with a "Back to movies" `PrimaryActionButton`, pinned in the same place.
- **Choosing how far an arrow moves:** holding an arrow for a standard long press (500 ms) opens its `StepPicker` above it, with one light haptic, also while a tap on that arrow is disabled.
  The viewer then picks in one of two ways: slide the same finger onto an option and let go (#526), or lift it, press an option and let go, sliding to another first if they like (#533).
  Both work the same: the option under the finger is marked, from the moment a press touches it, and it's always the one letting go picks; an option's target is the same square at any size it's drawn.
  Letting go anywhere else, or a touch the system cancels, picks nothing and leaves the picker open.
  A press that starts on the capsule's edge marks and picks nothing, wherever it slides.
  One finger at a time marks: the one that opened the picker until it lifts, then the first to press an option, and once the picker closes it does nothing more.
  Another finger's tap on an option still picks it, except on the one the first finger pressed, where it does nothing until that finger lifts.
  Lifting the finger never moves the timer.
  Picking 5, 15 or 30 sets only that arrow, closes the picker and announces "Back button skips 15 seconds", with no haptic and without moving the timer.
  Each arrow keeps its number for every movie and after the app restarts; a number that is missing or can't be read is 5, and one that can't be saved applies until the app closes, with no message.
  The picker overlays the screen, so nothing moves; it covers part of the ring and the start of the description.
  It stays clear of the countdown's digits, which is why it's compact on a short screen: its top is never above the line they stand on.
  Under 544 dp inside the safe areas, such as 320×568 with both a status and a navigation bar, it can still cover a little of them under a 2-line title.
  It fades and rises in over `quick`, and only fades out.
  While it's open the timer keeps running and warnings still vibrate.
  Letting go on the current number closes it without a change.
  So does a tap on the current number or anywhere else, which does nothing else, except "<", which leaves the timer in one tap.
  System Back closes it before leaving the timer, and it goes with the arrows when the movie finishes.
  A screen reader can still activate another control while it's open, which closes the picker and also acts, as with the End movie menu; so do the ring's 5-minute steps and the arrows' own action, which then opens that arrow's picker.
  With the End movie menu open a hold only closes the menu, and while the dot is held it does nothing.
  Nothing about it makes a sound or depends on where the scares are.
- **Dragging the dot:** while playing or paused, the viewer holds the knob for `dotHold` and drags it round the ring to move through the movie.
  Only a press that starts within `knobTarget` across the dot and stays still grabs it; a tap, a swipe across it or a touch elsewhere on the ring does nothing.
  The grab circle doesn't scale with the ring, and on a small screen it moves down to stay whole when the dot is at 12 o'clock.
  On a grab a white 20% `knobHalo` fades in behind the knob over `quick`, with one light tap; it fades out on release.
  The dot never jumps to the finger: it moves by the finger's change in angle round the ring's center, at any distance, in whole seconds and with no animation.
  It stops at 0:00:00 and at the end, with one light tap each time it gets there, and waits there until the finger comes back past the stop, so it never jumps across 12 o'clock.
  While held, `DraggedTimeReadout` replaces the readout, as a cut: "Elapsed" in `timerLabel`, the dragged time as `h:mm:ss` in `countdownLong`, and a line in `elapsed` with the next scare from there, "Next scare in" and its time, "Jump scare now" in `error` at w600, or "No more warnings".
  It reads the same while paused, and the type, the description and the dot's color follow the dragged time too; the marks stay.
  With spoiler-free on, or until the saved choice is read, only "Elapsed" and the time show, and the dot stays orange, so the viewer can't search for the scares.
  At the end of a movie with a runtime it reads "Release to finish" and the runtime, with no other line.
  Letting go sets the timer there, still playing or paused, with no haptic, and at the runtime it finishes the movie; a hold without a move leaves the timer alone.
  Nothing warns and the movie doesn't finish while held; afterwards the warnings follow the same rules as the skip arrows.
  A movie with no runtime ends at its last scare, never finishes, and can't be dragged with spoiler-free on, because its end would show when that scare is.
  While held, every other touch is ignored, even one that began before the grab, nothing is announced, and nothing else on the screen moves.
  A call, a screen lock, an app switch, system Back or any other interruption leaves the timer as if the dot was never grabbed.
  With the End movie menu open, a press on the dot only closes the menu.
  Screen reader users take the 5-minute steps above instead.
  The knob's sizes are in `AppTimerLayout` and scale with the ring, except `knobTarget`.
- **Background warnings:** the warning itself is drawn by the OS: the title "Jump scare coming up", no body, never the scare's type, time or description, the same text on the lock screen, and no badge.
  On Android it uses the "Jump scare warnings" channel ("Quiet buzz at each jump scare"), silent, with vibration and no lights.
  iOS plays a bundled silent sound, never the default one, because a soundless iOS notification doesn't vibrate: the viewer feels the buzz and hears nothing, with the ringer on or in silent mode.
  So the iOS permission prompt still asks for alerts and sound, since turning off the app's sounds in iOS Settings also stops the vibration.
  While the app is in use it vibrates as usual and shows no notification.
  Under the app switcher, Control Center or a system prompt, the notification warns instead.
  A scare that passed while the app wasn't in use never buzzes on return.
- **Closed app and launch:** a running movie carries on when the app is closed, by the phone or by a swipe from the app switcher.
  While it's closed, a playing movie sends one notification for each remaining scare, with the viewer's lead time and Major-only setting; a paused, ended or finished one sends none.
  Reopening the app, from its icon or from a warning, opens that movie's timer, one Back from Movies, wherever the viewer was before.
  A playing movie counts the time the app was closed, and never goes back if the phone's clock was moved back; a paused one is still paused at the same time, however long ago.
  The timer appears as a cut, with no haptic, sound or notice, because the viewer didn't navigate; Back slides it out as usual.
  Until the list and the warning settings are ready, Movies keeps its loading view, so the list never flashes before the timer.
  If the list fails to load, the error view shows as usual, and a successful "Try again" opens the timer.
  If the viewer is on another tab or screen, or searching, when the movie is restored, nothing jumps, then or later: the now-playing bar shows it.
  A scare that passed while the app was closed never buzzes; a scare still ahead warns once, at once on reopening if its warning time passed with no notification.
  Movies opens as usual, with no message, when the saved session can't be read, or its movie was ended, is over or is no longer in the list; a playing movie with no runtime is over at its last scare.
  With notifications not allowed nothing arrives while the app is closed, and on Android a force stop, a phone restart and some phones' swipe-away drop the warnings until the app is reopened.
- **Ending a movie:** while playing or paused, the "…" `EndMovieMenuButton` sits at the end of the timer's header, the point farthest from the bottom block, so a fumbled tap on pause or a skip arrow can't reach it.
  It is the last stop in the header's reading order.
  Tapping it opens it in place into the End movie capsule, over the title's end, so nothing else moves.
  While it's open, any tap outside it only closes it (pause and the skip arrows do nothing), except "<", which leaves the timer in one tap as it does with the menu closed (the session keeps running).
  System Back closes it before leaving the timer.
  A screen reader can still activate another control while it's open, which closes the menu and also acts: Flutter can't consume semantics actions outside a region, so the menu offers its own dismiss action instead.
  Tapping End movie opens `EndMovieSheet` (no haptic or sound) with the menu still open behind it; the timer keeps running behind the sheet.
  "End movie" there pops the timer like "Back to movies" and ends the session after the exit transition, so the now-playing bar goes away; "Keep watching", a scrim tap, a swipe down or Back returns to the timer with the menu still open.
  A finished movie has no menu (an open one fades out): "Back to movies" ends the session in one tap, with no sheet.
  One minute after the movie finishes (its runtime, or its last scare if later) the session ends by itself, with no sheet, announcement, haptic or sound: on that movie's timer the screen leaves like "Back to movies", and elsewhere the now-playing bar just hides.
  A paused movie or one with no runtime never finishes on its own, so only End movie ends it.
  - `EndMovieSheet`: a `ConfirmSheet`: the heading "End this movie?", the body "Warnings for <title> will stop, and the timer will reset." (the title only, no scare details), the safe choice "Keep watching", and the other "End movie".
