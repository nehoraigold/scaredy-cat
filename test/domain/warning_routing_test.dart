import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_routing.dart';

void main() {
  group('AC-10: WarningRouting.destination', () {
    for (final (hasNotifications, canPairWatch, expected) in [
      (false, false, WarningDestination.none),
      (false, true, WarningDestination.none),
      (true, false, WarningDestination.phone),
      (true, true, WarningDestination.phoneOrWatch),
    ]) {
      test('notifications $hasNotifications, watch $canPairWatch '
          '→ $expected', () {
        expect(
          WarningRouting.destination(
            hasNotifications: hasNotifications,
            canPairWatch: canPairWatch,
          ),
          expected,
        );
      });
    }
  });
}
