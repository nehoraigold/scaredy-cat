# Warning test

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Warning test** (pushed over Warnings, #356, or over a movie's page from its offer, #188): `headerTop` below the top safe area, `screenEdge` sides, then `ScreenHeader` "Test warnings".
  The step's content scrolls behind the `BottomFade` and its buttons, which float in `FloatingBottomBar` `dockEdge` from the sides, `dockGap` apart, primary first; there is no now-playing bar.
  Secondary buttons are `regular` (`actionButton` high), not the mockup's 54 dp, so every button is at least 56 dp.
  A new step fades over `fade` (a cut with reduce-motion) and is heard once as a live region.
  Each visit starts at Start and reads the permission again; leaving while waiting cancels the test.
  A failed save of the answer shows the save error card on Warnings.
  The values come from `AppWarningTestLayout` and `AppWarningTestTypography`.
  - **Start:** the intro "Check that you will feel a warning with your phone locked." in `instruction` (`AppSurfaceColors.instruction`) with `instructionTop` above, `instructionInset` at the sides and `instructionBottom` below, an `AppCard` of three numbered steps ("Tap Send test warning.", "Lock your phone.", "Wait about 10 seconds."; each number in `secondary` on a round `stepBadge`, not read out), then the note "Silent mode is fine.
    Focus or Do Not Disturb must be off." in `note` (`onSurfaceVariant`).
    Primary "Send test warning" once notifications are allowed.
    While the permission is read there's no button; while notifications are not asked or denied, the `NotificationStatusCard` follows, `sectionGap` below, and there's no Send.
  - **Waiting:** a `ring` countdown (`TimerRingPainter` with `RingGeometry.warningTest`: a `ringStroke` arc, no dot) filling as the test comes due, with the seconds left in `countdown`, then "Lock your phone now" (`statusTitle`) over "A test warning arrives soon." (`detail`, `testDetail`), then "Keep it locked for about 10 seconds.
    Opening the app early stops the test." (`hint`, `onSurfaceVariant`).
    Secondary "Cancel test".
    The ring and seconds are never read, so screen readers hear Waiting once.
  - **Question and Felt:** the cat at `logoStatus` (confused, then happy), `catTop` below the header, over a title (`statusTitle`) and a detail (`detail`, `onSurfaceVariant`).
    Question: "Did you feel the test warning?", "Your answer shows in Settings, so you know which device buzzes.", then primary "Yes, on my phone", "Yes, on my watch" and "No, I didn't feel it" on iPhone, or primary "Yes" and "No, I didn't feel it" on Android.
    Felt: "You're set", then "You will feel warnings on your phone while it is locked." or, for the watch, "You will feel warnings on your watch while your phone is locked.", and primary "Done".
  - **Not felt:** a warning `StatusCard` ("No buzz. Let's find out why.")
    `sectionGap` below the header, then the "Things to check" heading and one `DividedCard` of closed `ExpandableCardRow`s (title in `settingTitle`, help lines in `statusMessage`, `testDetail`).
    On iPhone the rows are the #262 text: "Focus is on", "Vibration is off", "Notifications are off for ScaredyCat", then "Apple Watch" last, since the app can't tell whether a watch is paired.
    On Android, one row, "Notifications for ScaredyCat".
    Primary "Test again", secondary "Done".
  - **App still open, came back early** (`bell`) **and send error** (`scareWarning`, warning): a `StatusCard` `sectionGap` below the header with the words in `WarningTestMessages`, and primary "Try again".
