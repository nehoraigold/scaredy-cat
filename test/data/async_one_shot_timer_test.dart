import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/async_one_shot_timer.dart';

const _delay = Duration(minutes: 1);

void main() {
  test('AC-23: fires once after the delay', () {
    fakeAsync((async) {
      var runs = 0;
      AsyncOneShotTimer().start(_delay, () => runs++);

      async.elapse(_delay - const Duration(milliseconds: 1));
      expect(runs, 0);
      async.elapse(const Duration(milliseconds: 1));
      expect(runs, 1);
      async.elapse(_delay * 3);
      expect(runs, 1);
    });
  });

  test('AC-23: start replaces a pending action', () {
    fakeAsync((async) {
      final runs = <String>[];
      AsyncOneShotTimer()
        ..start(_delay, () => runs.add('first'))
        ..start(_delay, () => runs.add('second'));

      async.elapse(_delay * 2);

      expect(runs, ['second']);
    });
  });

  test('AC-23: cancel prevents the action, and is safe with none', () {
    fakeAsync((async) {
      var runs = 0;
      final timer = AsyncOneShotTimer()..cancel();
      timer
        ..start(_delay, () => runs++)
        ..cancel();

      async.elapse(_delay * 2);

      expect(runs, 0);
      expect(async.pendingTimers, isEmpty);
    });
  });
}
