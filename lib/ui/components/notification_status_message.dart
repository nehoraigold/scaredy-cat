import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';

/// The glyph and words for each background warning state: the only place
/// that knows this copy. None of it mentions a scare, so it can't spoil one.
abstract final class NotificationStatusMessage {
  static const turnOnLabel = 'Turn on background warnings';

  /// Null for [BackgroundWarningAccess.unsupported], which shows no card.
  static StatusMessage? of(BackgroundWarningAccess access) => switch (access) {
    BackgroundWarningAccess.unsupported => null,
    BackgroundWarningAccess.notRequested => notRequested,
    BackgroundWarningAccess.allowed => allowed,
    BackgroundWarningAccess.denied => denied,
  };

  static const notRequested = StatusMessage(
    AppGlyph.bell,
    'Background warnings are off. Allow notifications to get a buzz when the '
    'screen is locked or you switch apps.',
  );
  static const allowed = StatusMessage(
    AppGlyph.bell,
    'Background warnings are on. You will get a quiet notification at each '
    'jump scare if you leave the app or lock the screen.',
  );
  static const denied = StatusMessage(
    AppGlyph.scareWarning,
    'Background warnings are off. Keep the app open and the screen on to feel '
    'every warning. You can turn notifications on in your phone settings.',
    isWarning: true,
  );
}
