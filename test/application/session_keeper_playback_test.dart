import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/latest_session_save.dart';
import 'package:scaredy_cat/application/playback/session_keeper.dart';

import '../fakes/fake_saved_session_store.dart';
import '../fakes/scare_at.dart';
import 'one_warner_rig.dart';

const _firstScare = Duration(minutes: 2);
const _secondScare = Duration(minutes: 5);

/// The keeper over the real controller and background warnings, with a 3 s
/// lead, so both clocks and the notification hand-over are the real rules.
({OneWarnerRig rig, FakeSavedSessionStore store}) _keep() {
  final rig = OneWarnerRig(
    movie: movieWithScaresAt('Movie M', [
      _firstScare,
      _secondScare,
    ], runtime: const Duration(minutes: 10)),
    lead: seconds(3),
  );
  final store = FakeSavedSessionStore();
  final keeper = SessionKeeper(
    playback: rig.playback,
    save: LatestSessionSave(store),
    now: rig.wallClock.call,
  );
  addTearDown(keeper.dispose);
  return (rig: rig, store: store);
}

void main() {
  test('AC-7: ticks save only when a scare warns', () async {
    final (:rig, :store) = _keep();
    rig.playback.start();
    await pumpEventQueue();
    expect(store.calls, hasLength(1));
    store.calls.clear();

    for (var second = 1; second < 600; second++) {
      rig.tickAt(seconds(second));
      await pumpEventQueue();
    }

    expect(store.calls.map((session) => session?.position), [
      _firstScare - seconds(3),
      _secondScare - seconds(3),
    ]);
  });

  test('AC-10: returning after a notification fired leaves that scare to '
      'it', () async {
    final (:rig, :store) = _keep();
    rig.playTo(seconds(60));
    await rig.leave();
    expect(store.saved?.warned.byNotification, {_firstScare, _secondScare});

    rig
      ..suspendUntil(seconds(130))
      ..appUse.comeBack();
    await pumpEventQueue();

    expect(store.saved?.warned.byNotification, {_firstScare});
  });

  test('AC-4: moving a paused movie into the lead time notifies after the '
      'warning', () {
    final (:rig, store: _) = _keep();
    rig
      ..playTo(seconds(104))
      ..playback.pause();
    final warnedThroughs = <Duration>[];
    rig.playback.addListener(
      () => warnedThroughs.add(rig.playback.warned.through),
    );

    rig.playback.adjustBy(seconds(15));

    expect(rig.alerted, [_firstScare]);
    expect(warnedThroughs.last, seconds(119 + 3));
  });
}
