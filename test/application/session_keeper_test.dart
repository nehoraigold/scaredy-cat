import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/latest_session_save.dart';
import 'package:scaredy_cat/application/playback/session_keeper.dart';

import '../fakes/fake_saved_session_store.dart';
import '../fakes/fake_session_playback.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/scare_at.dart';

const _justBelowOneSecond = Duration(milliseconds: 999);

final _movie = movieWithScaresAt('Movie M', [seconds(120), seconds(300)]);

void main() {
  late FakeSessionPlayback playback;
  late FakeSavedSessionStore store;
  late FakeWallClock wallClock;
  late SessionKeeper keeper;

  setUp(() {
    playback = FakeSessionPlayback();
    store = FakeSavedSessionStore();
    wallClock = FakeWallClock();
    keeper = SessionKeeper(
      playback: playback,
      save: LatestSessionSave(store),
      now: wallClock.call,
    );
    addTearDown(keeper.dispose);
  });

  /// Plays the movie at 1:00 and forgets the calls that took.
  Future<void> playFromOneMinute() async {
    playback
      ..select(_movie)
      ..moveTo(seconds(60))
      ..play();
    await pumpEventQueue();
    store.calls.clear();
  }

  Future<void> moveBy(Duration shift) {
    playback.moveTo(playback.exactElapsed + shift);
    return pumpEventQueue();
  }

  group('AC-8: a playing movie whose start shifts', () {
    setUp(playFromOneMinute);

    for (final direction in [1, -1]) {
      test('by 999 ms (x $direction) is not saved', () async {
        await moveBy(_justBelowOneSecond * direction);

        expect(store.calls, isEmpty);
      });

      test('by exactly 1 s (x $direction) is saved once', () async {
        await moveBy(seconds(1) * direction);

        expect(store.calls, hasLength(1));
        expect(store.saved?.position, seconds(60 + direction));
      });
    }

    test('by 600 ms twice is saved the second time', () async {
      const shift = Duration(milliseconds: 600);
      await moveBy(shift);
      expect(store.calls, isEmpty);

      await moveBy(shift);

      expect(store.calls, hasLength(1));
      expect(store.saved?.position, seconds(60) + shift * 2);
    });

    test(
      'because the phone clock went back is saved with the new time',
      () async {
        wallClock.advance(const Duration(hours: -1));
        playback.tick();
        await pumpEventQueue();

        expect(store.calls, hasLength(1));
        expect(store.saved?.savedAt, wallClock.current);
      },
    );
  });

  test('AC-17: a session that is over is removed exactly once', () async {
    await playFromOneMinute();

    playback
      ..select(_movie)
      ..finish()
      ..select(null)
      ..tick();
    await pumpEventQueue();

    expect(store.calls, [null]);
    expect(store.saved, isNull);
  });

  test('AC-17: a session identical to the removed one is written', () async {
    await playFromOneMinute();
    final removed = store.saved;
    playback.finish();
    await pumpEventQueue();

    playback.play();
    await pumpEventQueue();

    expect(store.removalCount, 1);
    expect(store.saved?.position, removed?.position);
    expect(store.saved?.savedAt, removed?.savedAt);
  });

  test('AC-18: with nothing selected yet, nothing is removed', () async {
    playback.tick();
    await pumpEventQueue();

    expect(store.calls, isEmpty);
  });

  test('choosing a movie removes what an earlier run saved', () async {
    playback.select(_movie);
    await pumpEventQueue();

    expect(store.calls, [null]);
  });

  test('AC-19: dispose stops listening and removes nothing', () async {
    await playFromOneMinute();

    keeper.dispose();
    playback.select(null);
    await pumpEventQueue();

    expect(playback.isListenedTo, isFalse);
    expect(store.calls, isEmpty);
  });
}
