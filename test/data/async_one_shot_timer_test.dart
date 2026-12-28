import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/async_one_shot_timer.dart';

const _delay = Duration(minutes: 1);
const _justBefore = Duration(seconds: 59);
const _rest = Duration(seconds: 1);

void main() {
  test('AC-23: fires once after the delay', () {
    fakeAsync((async) {
      var fired = 0;
      AsyncOneShotTimer().start(_delay, () => fired++);

      async.elapse(_justBefore);
      expect(fired, 0);
      async.elapse(_rest);
      expect(fired, 1);
      async.elapse(_delay * 2);
      expect(fired, 1);
    });
  });

  test('AC-23: start replaces a pending action', () {
    fakeAsync((async) {
      final fired = <String>[];
      AsyncOneShotTimer()
        ..start(_delay, () => fired.add('first'))
        ..start(_delay, () => fired.add('second'));

      async.elapse(_delay * 2);

      expect(fired, ['second']);
    });
  });

  test('AC-23: start restarts the delay', () {
    fakeAsync((async) {
      var fired = 0;
      final timer = AsyncOneShotTimer()..start(_delay, () => fired++);
      async.elapse(_justBefore);
      timer.start(_delay, () => fired++);

      async.elapse(_justBefore);
      expect(fired, 0);
      async.elapse(_rest);
      expect(fired, 1);
    });
  });

  test('AC-23: cancel prevents the action', () {
    fakeAsync((async) {
      var fired = 0;
      AsyncOneShotTimer()
        ..start(_delay, () => fired++)
        ..cancel();

      async.elapse(_delay * 2);

      expect(fired, 0);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('AC-23: cancel with nothing pending is safe', () {
    fakeAsync((async) {
      AsyncOneShotTimer()
        ..cancel()
        ..cancel();

      expect(async.pendingTimers, isEmpty);
    });
  });
}
