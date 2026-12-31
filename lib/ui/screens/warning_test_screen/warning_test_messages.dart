import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';

/// The glyph and words of each test step shown as a status card: the only
/// place that knows this copy. None of it names a movie or a scare.
abstract final class WarningTestMessages {
  static const appWasOpen = StatusMessage(
    AppGlyph.bell,
    'The app was still open, so nothing was sent. Lock your phone and try '
    'again.',
  );
  static const cameBackEarly = StatusMessage(
    AppGlyph.bell,
    'You came back early. Lock your phone and wait for the buzz.',
  );
  static const sendFailed = StatusMessage(
    AppGlyph.scareWarning,
    "Couldn't send the test. Try again.",
    isWarning: true,
  );
  static const notFelt = StatusMessage(
    AppGlyph.scareWarning,
    "No buzz. Let's find out why.",
    isWarning: true,
  );
}
