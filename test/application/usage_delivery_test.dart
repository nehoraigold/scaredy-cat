import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/usage_queue.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/long_movies.dart';
import '../fakes/report_capture.dart';
import '../fakes/scare_at.dart';
import 'usage_rig.dart';

void main() {
  for (final (name, stop, last) in [
    ('pausing', (UsageRig rig) => rig.playback.pause(), 'paused'),
    (
      'finishing',
      (UsageRig rig) => rig.timer.clock.tickAt(minutes(100)),
      'finished',
    ),
  ]) {
    test('#536 AC-35: skips and ticks send nothing while playing, then $name '
        'sends it all', () async {
      final rig = await UsageRig.started();
      rig.watch(longMovie);
      rig.timer.clock.tickAt(minutes(20));
      rig.playback.adjustBy(seconds(5));
      rig.timer.clock.tickAt(minutes(21));
      await pumpEventQueue();
      expect(rig.sender.requests, isEmpty);

      stop(rig);
      await pumpEventQueue();

      expect(rig.sender.sentNames, [
        ['started', 'adjusted', last],
      ]);
    });
  }

  test('#536 AC-35: nothing is sent while the app is hidden', () async {
    final rig = await UsageRig.started();
    rig.visibility.hide();
    await rig.changeSetting();
    expect(rig.sender.requests, isEmpty);

    rig.visibility.show();
    await pumpEventQueue();

    expect(rig.sender.sentNames, [
      [settingEvent],
    ]);
  });

  test('#536 AC-37: offline, 100 equal events wait, one more is dropped, and '
      'a later run sends all 100 in one request', () async {
    final store = InMemoryPreferenceStore({'usage_data': true});
    final rig = await UsageRig.started(store: store, movie: longMovie);
    rig.sender.accepts = false;
    rig.playback
      ..start()
      ..pause();
    while (rig.queued.length < UsageQueue.maxEvents) {
      await rig.changeSetting();
    }
    expect(rig.queued, hasLength(100));

    await rig.changeSetting();
    expect(rig.queued, hasLength(100));
    rig.close();
    final next = await UsageRig.started(store: store);

    final sent = next.sender.requests.single;
    expect(sent, hasLength(100));
    expect(sent.map((report) => report.kind).toSet(), {
      DiagnosticKind.timer,
      DiagnosticKind.setting,
    });
    expect(next.queued, isEmpty);
  });

  test('#536 AC-38: an equal event raised during a send stays queued and is '
      'sent next', () async {
    final rig = await UsageRig.started();
    rig.sender.holdsAnswers = true;
    await rig.changeSetting();
    await rig.changeSetting();
    expect(rig.sender.requests, hasLength(1));

    rig.sender.answer(accepted: true);
    await pumpEventQueue();
    expect(rig.queued, [settingEvent]);
    expect(rig.sender.requests, hasLength(2));

    rig.sender.answer(accepted: true);
    await pumpEventQueue();
    expect(rig.queued, isEmpty);
  });

  test('#536 AC-39: events that cannot be saved are still sent, and nothing '
      'is reported', () async {
    final reported = captureReports();
    final rig = await UsageRig.started(
      queueStore: InMemoryPreferenceStore()..failWrites = true,
    );

    await rig.changeSetting();

    expect(rig.sender.sentNames, [
      [settingEvent],
    ]);
    expect(reported, isEmpty);
  });
}
