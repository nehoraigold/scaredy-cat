import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_deadline.dart';

final _due = DateTime.utc(2026, 12, 29, 20, 0, 10);
final _deadline = WarningTestDeadline(_due);

DateTime _before(Duration left) => _due.subtract(left);

void main() {
  group('secondsLeft', () {
    test('rounds up to whole seconds', () {
      expect(_deadline.secondsLeft(_before(const Duration(seconds: 10))), 10);
      expect(
        _deadline.secondsLeft(_before(const Duration(milliseconds: 6500))),
        7,
      );
      expect(
        _deadline.secondsLeft(_before(const Duration(microseconds: 1))),
        1,
      );
    });

    test('is 0 at and after the due time', () {
      expect(_deadline.secondsLeft(_due), 0);
      expect(_deadline.secondsLeft(_due.add(const Duration(minutes: 1))), 0);
    });
  });

  test('hasPassed is true from the due time on', () {
    expect(
      _deadline.hasPassed(_before(const Duration(milliseconds: 1))),
      isFalse,
    );
    expect(_deadline.hasPassed(_due), isTrue);
    expect(_deadline.hasPassed(_due.add(const Duration(seconds: 1))), isTrue);
  });

  test('isWithin is true from the lead before the due time on', () {
    const lead = Duration(seconds: 2);
    expect(
      _deadline.isWithin(lead, _before(const Duration(milliseconds: 2001))),
      isFalse,
    );
    expect(_deadline.isWithin(lead, _before(lead)), isTrue);
    expect(_deadline.isWithin(lead, _due), isTrue);
  });
}
