import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';

final _schedule = JumpScareSchedule([
  scareAt(seconds(120)),
  scareAt(seconds(300)),
]);

WarnedScares _warned(
  Duration through, [
  Set<Duration> byNotification = const {},
]) => WarnedScares.restored(through: through, byNotification: byNotification);

void _expectSame(SavedSession one, SavedSession other, {required bool isSame}) {
  expect(one.restoresSameAs(other, _schedule), isSame);
  expect(other.restoresSameAs(one, _schedule), isSame);
}

void main() {
  group('AC-9: a restore differs when', () {
    test('the movie differs', () {
      _expectSame(
        buildSavedSession(movieId: 'a'),
        buildSavedSession(movieId: 'b'),
        isSame: false,
      );
    });

    test('only one is playing', () {
      _expectSame(
        buildSavedSession(),
        buildSavedSession(isPlaying: false),
        isSame: false,
      );
    });

    test('the paused position differs by 1 µs', () {
      _expectSame(
        buildSavedSession(isPlaying: false, position: seconds(60)),
        buildSavedSession(
          isPlaying: false,
          position: seconds(60) + const Duration(microseconds: 1),
        ),
        isSame: false,
      );
    });

    test('the scares left to notifications differ', () {
      final none = buildSavedSession(warned: _warned(seconds(60)));
      final first = buildSavedSession(
        warned: _warned(seconds(60), {seconds(120)}),
      );
      final second = buildSavedSession(
        warned: _warned(seconds(60), {seconds(300)}),
      );

      _expectSame(none, first, isSame: false);
      _expectSame(first, second, isSame: false);
    });

    test('the next scare to warn about differs', () {
      _expectSame(
        buildSavedSession(warned: _warned(seconds(119))),
        buildSavedSession(warned: _warned(seconds(120))),
        isSame: false,
      );
    });
  });

  group('AC-9: a restore is the same when only through differs and', () {
    test('the next scare is the same', () {
      _expectSame(
        buildSavedSession(warned: _warned(seconds(120))),
        buildSavedSession(warned: _warned(seconds(299))),
        isSame: true,
      );
    });

    test('no scare is left', () {
      _expectSame(
        buildSavedSession(warned: _warned(seconds(300))),
        buildSavedSession(warned: _warned(seconds(500))),
        isSame: true,
      );
    });
  });

  test('a paused session is the same however much later it is saved', () {
    final savedAt = DateTime.utc(2026, 12, 29, 20);

    _expectSame(
      buildSavedSession(isPlaying: false, savedAt: savedAt),
      buildSavedSession(
        isPlaying: false,
        savedAt: savedAt.add(const Duration(hours: 1)),
      ),
      isSame: true,
    );
  });
}
