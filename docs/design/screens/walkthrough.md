# Walkthrough

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Walkthrough** (pushed over Settings from its How it works row, #547): three short steps that teach the core loop: feel a warning, keep the timer in sync, choose what you see.
  It can be opened any number of times, and each visit starts at step 1, untried.
  All its content is fixed, so it has no loading, empty or offline state, and it shows nothing from the movie data.
  A running movie keeps running and its warnings still vibrate, but there is no now-playing bar here.
- **Layout:** a `DockedActionsFrame`, as the warning test has: `headerTop` below the top safe area, `screenEdge` sides, and the buttons floating at the bottom.
  Every step starts at the top of the page.
  A new step replaces the old one as a cut.
- **Header row:** `backButton` high on every step, with no title.
  On steps 2 and 3 it starts with a round `GlassIconButton` Back.
  It ends with `StepProgress`: one `stepSegment` capsule per step, `xs` apart, `secondary` up to the current step and `secondaryEdge` after it.
  `stepSegment` is in `AppWalkthroughLayout`.
- **Every step:** `statusGap` below the header row, the title in `statusTitle` (`onSurface`), then `statusDetailGap` and the detail in `statusDetail` (`onSurfaceVariant`), both centered, then `lg` and the step's content.
  - **Step 1:** the normal cat at `logoStatus` comes first, with `statusGap` below it, then "Brace for every scare" and "Your phone buzzes when a jump scare is coming."
    The content is a `StatusCard` (`vibrate`), "Try it now, so you'll know it in the dark.", with an `inCard` `SecondaryActionButton` "Try a warning".
    Each tap gives one jump scare vibration, with no sound, whatever the "Warn me" settings.
    After the first try the words become "Feel nothing? Check vibration in your phone's settings." until the walkthrough closes.
    On a phone that can't vibrate, the card is the `HapticStatusMessage.unavailable` warning, with no button.
  - **Step 2:** "Keep time with the movie", then "Warnings follow the timer."
    The content is one `DividedCard` of three `GuideRow`s: **Pick your movie** (`movies`), "Browse or search the list."; **Start together** (`play`), "Tap Watch Movie as it begins. Pause when you pause it."; **Out of sync?** (`skipForward`), "Tap the arrows, or hold the ring's dot and drag it."
  - **Step 3:** "You choose what you see", then "Warnings are the same either way."
    The content is a `DividedCard` with the real Spoiler-free switch, then `hintTop` and "Change it any time in Settings › General." in `hint` (`onSurfaceVariant`), centered.
    The switch is described in [settings](settings.md): a change applies and is saved at once.
    A failed save puts it back and shows the Settings save error card above it, with `headingTop` above the error card.
    An earlier failure is forgotten when the walkthrough opens.
- `GuideRow`: one thing to do, not tappable: a `GlyphTile`, then a title in `settingTitle` (`onSurface`) over a text in `settingHelp` (`onSurfaceVariant`), spaced as a `SettingsAreaRow`.
- **Buttons:** `PrimaryActionButton` "Next", or "Done" on step 3, then a `regular` `SecondaryActionButton` "Skip", `dockGap` apart.
  On step 3 Skip is hidden but keeps its space, so the primary button never moves.
  They are silent and have no haptic.
- **Leaving:** Skip and Done close it at once and return to Settings.
  The header Back and system Back go to the previous step, and system Back closes step 1.
  The iOS edge swipe closes step 1 and does nothing on steps 2 and 3.
- **Screen readers:** a new step is announced once, "Step 2 of 3", then its title; opening the walkthrough announces nothing.
  They read Back, the progress ("Step 2 of 3"), the title (a header), the detail, the content, the primary button, then Skip.
  Each `GuideRow` is one node, the cat and glyphs are never read, and neither is the hidden Skip.
