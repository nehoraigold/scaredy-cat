# Ready

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

- **Ready** (opened by Watch Movie, before the timer): `headerTop` below the top safe area, then `ScreenHeader` with the movie title (no details), the instruction ("Press Start when the movie itself begins, after the trailers and ads.") in `instruction` (`AppSurfaceColors.instruction`) with `instructionTop` above, `instructionInset` at the sides and `instructionBottom` below, then with `readyStackGap` between them (and no gap for a hidden card): a warning `StatusCard` with `HapticStatusMessage.unavailable` only where the phone can't vibrate, the `NotificationStatusCard`, and the `WarningTestOfferCard` (#188).
  Ready doesn't test vibration: the background warning test in Settings › Warnings replaced that.
  The content scrolls behind the `BottomFade` and the `PrimaryActionButton` "Start" (Play glyph), which floats in `FloatingBottomBar` `dockEdge` from the sides, as Movie's now-playing bar does, and ends clear of it.
  Start is always enabled, even when vibration is unavailable or background warnings are off.
  No scares, times or descriptions (no spoilers).
  - Vibration unavailable is a warning, with the `scareWarning` glyph.
  - Each Ready visit reads the permission for background warnings again.
  - The background warning itself is drawn by the OS: the title "Jump scare coming up", no body, never the scare's type, time or description, the same text on the lock screen, and no badge.
    On Android it uses the "Jump scare warnings" channel ("Quiet buzz at each jump scare"), with vibration and no lights.
    Background jump-scare notifications: Android is silent with vibration. iOS plays a bundled silent sound, never the default one, because a soundless iOS notification doesn't vibrate: the viewer feels the buzz and hears nothing, with the ringer on or in silent mode.
    So the iOS permission prompt still asks for alerts and sound, since turning off the app's sounds in iOS Settings also stops the vibration.
    While the app is in use it vibrates as usual and shows no notification.
    Under the app switcher, Control Center or a system prompt, the notification warns instead.
    A scare that passed while the app wasn't in use never buzzes on return.
  - `WarningTestOfferCard` (#188): a `StatusCard` with the `vibrate` glyph and "Make sure you will feel warnings with your phone locked.", whose action is an `inCard` `SecondaryActionButton` "Test warnings" then, `xs` below, a `TextActionButton` "Not now".
    It shows only through `WarningTestOffer.isDue`: where background warnings arrive, once they're allowed (never while the permission is read, not asked or denied), while no test has been answered and "Not now" was never tapped.
    "Test warnings" opens the warning test over Ready; once it's answered (felt or not), Ready shows no offer, then or later.
    "Not now" hides it at once and for good; if saving that fails, it stays hidden until the app restarts, with no error.
