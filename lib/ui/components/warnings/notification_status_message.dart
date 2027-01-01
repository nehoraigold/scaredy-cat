import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';

/// The glyph and words while background warnings are off: the only place that
/// knows this copy. None of it mentions a scare, so it can't spoil one.
abstract final class NotificationStatusMessage {
  static const turnOnLabel = 'Turn on background warnings';

  /// Null unless background warnings are off, and then no card shows.
  static StatusMessage? of(BackgroundWarningAccess access) => switch (access) {
    BackgroundWarningAccess.unsupported ||
    BackgroundWarningAccess.allowed => null,
    BackgroundWarningAccess.notRequested => notRequested,
    BackgroundWarningAccess.denied => denied,
  };

  static const notRequested = StatusMessage(
    AppGlyph.bell,
    'Background warnings are off. Allow notifications to get a buzz when the '
    'screen is locked or you switch apps.',
  );
  static const denied = StatusMessage(
    AppGlyph.scareWarning,
    'Background warnings are off. Keep the app open and the screen on to feel '
    'every warning. You can turn notifications on in your phone settings.',
    isWarning: true,
  );
}
