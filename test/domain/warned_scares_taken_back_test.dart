import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/scare_at.dart';

const _lead = Duration(seconds: 3);

/// What stays left to notifications out of scares at [scareSeconds].
Set<Duration> _leftAfter(
  List<int> scareSeconds, {
  required int? undelivered,
  Duration position = const Duration(minutes: 10),
}) => WarnedScares.none
    .withNotifications(scareSeconds.map(seconds).toSet())
    .takenBack(undelivered, position: position, lead: _lead)
    .byNotification;

void main() {
  group('#402 AC-19: taking back', () {
    for (final (undelivered, left) in [
      (0, [10, 20, 30]),
      (1, [10, 20]),
      (2, [10]),
      (3, <int>[]),
      (4, <int>[]),
      (null, <int>[]),
    ]) {
      test('$undelivered undelivered gives back the latest, in any order', () {
        for (final order in [
          [10, 20, 30],
          [30, 10, 20],
        ]) {
          expect(
            _leftAfter(order, undelivered: undelivered),
            left.map(seconds).toSet(),
          );
        }
      });
    }

    test('gives back a scare whose notification can not have fired yet', () {
      const position = Duration(seconds: 60);
      final latest = position + _lead + seconds(1);

      Set<Duration> leftOf(Duration scare) => WarnedScares.none
          .withNotifications({scare})
          .takenBack(0, position: position, lead: _lead)
          .byNotification;

      expect(leftOf(latest), {latest});
      expect(leftOf(latest + const Duration(microseconds: 1)), isEmpty);
    });

    test('keeps what the app already warned about', () {
      final warned = WarnedScares.restored(
        through: seconds(63),
        byNotification: {seconds(120)},
      ).takenBack(null, position: seconds(60), lead: _lead);

      expect(warned.through, seconds(63));
    });
  });
}
