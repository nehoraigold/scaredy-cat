import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/fix_checks.dart';

List<String> _titles(WarningDestination destination) => [
  for (final check in FixChecks.of(destination)) check.title,
];

void main() {
  test('AC-26: each destination gets its own checks', () {
    expect(_titles(WarningDestination.phoneOrWatch), [
      'Focus is on',
      'Vibration is off',
      'Notifications are off for ScaredyCat',
      'Apple Watch',
    ]);
    expect(_titles(WarningDestination.phone), ['Notifications for ScaredyCat']);
    expect(_titles(WarningDestination.none), isEmpty);
  });

  test('AC-26: every check has at least one help line', () {
    for (final check in [...FixChecks.iPhone, ...FixChecks.android]) {
      expect(check.lines, isNotEmpty, reason: check.title);
    }
  });
}
