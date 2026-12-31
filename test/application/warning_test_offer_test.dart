import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

bool _isDue(
  WarningDestination destination,
  BackgroundWarningAccess? access,
  WarningTestResult result, {
  required bool isDismissed,
}) => WarningTestOffer.isDue(
  destination: destination,
  access: access,
  result: result,
  isDismissed: isDismissed,
);

void main() {
  test('AC-3: due only where warnings arrive, allowed, untested and not '
      'dismissed', () {
    var dueCount = 0;
    for (final destination in WarningDestination.values) {
      for (final access in [null, ...BackgroundWarningAccess.values]) {
        for (final result in WarningTestResult.values) {
          for (final isDismissed in [false, true]) {
            final isDue = _isDue(
              destination,
              access,
              result,
              isDismissed: isDismissed,
            );
            if (isDue) dueCount++;
            expect(
              isDue,
              destination != WarningDestination.none &&
                  access == BackgroundWarningAccess.allowed &&
                  result == WarningTestResult.notTested &&
                  !isDismissed,
              reason: '$destination $access $result dismissed: $isDismissed',
            );
          }
        }
      }
    }
    expect(dueCount, 2, reason: 'phone and phoneOrWatch only');
  });

  test('E-6: either an answer or a dismissal alone hides the offer', () {
    const allowed = BackgroundWarningAccess.allowed;
    const phone = WarningDestination.phone;
    expect(
      _isDue(phone, allowed, WarningTestResult.feltOnPhone, isDismissed: false),
      isFalse,
    );
    expect(
      _isDue(phone, allowed, WarningTestResult.notFelt, isDismissed: false),
      isFalse,
    );
    expect(
      _isDue(phone, allowed, WarningTestResult.notTested, isDismissed: true),
      isFalse,
    );
  });
}
