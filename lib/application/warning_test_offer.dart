import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/domain/warning_destination.dart';
import 'package:scaredy_cat/domain/warning_test_result.dart';

/// When Ready offers the background warning test: only where background
/// warnings arrive, once they're allowed, until a test is answered or the
/// offer is dismissed.
abstract final class WarningTestOffer {
  /// [access] is null until this visit's check answers, which never offers.
  static bool isDue({
    required WarningDestination destination,
    required BackgroundWarningAccess? access,
    required WarningTestResult result,
    required bool isDismissed,
  }) =>
      destination != WarningDestination.none &&
      access == BackgroundWarningAccess.allowed &&
      result == WarningTestResult.notTested &&
      !isDismissed;
}
