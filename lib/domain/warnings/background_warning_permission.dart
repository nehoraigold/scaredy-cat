import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';

/// The viewer's permission for background warnings.
abstract interface class BackgroundWarningPermission {
  /// Never throws. A failed check, or a failed scheduling earlier in the
  /// session, reports [BackgroundWarningAccess.denied].
  Future<BackgroundWarningAccess> check();

  /// Shows the platform prompts if they can still be shown, then reports the
  /// result. Never throws.
  Future<BackgroundWarningAccess> request();
}
