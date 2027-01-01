import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';

import '../fakes/held_read_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_builder.dart';
import '../fakes/watched_key_preference_store.dart';
import 'crash_reports_rig.dart';

void main() {
  test('#543 AC-19: of more than 20 errors before the choice is read, 20 are '
      'held and sent', () async {
    final store = HeldReadPreferenceStore(CrashReportsPreference.key);
    final rig = await CrashReportsRig.started(store);
    rig.source.raiseAll(differentReports(25));
    await pumpEventQueue();
    expect(rig.sender.requests, isEmpty);

    store.release();
    await pumpEventQueue();

    expect(
      rig.sender.sentNames.expand((names) => names),
      namesOf(differentReports(20)),
    );
  });

  test('#543 AC-28: an error on every frame is one report, saved once and sent '
      'once', () async {
    final store = WatchedKeyPreferenceStore(PreferenceReportStore.key);
    final rig = await CrashReportsRig.started(store);
    rig.visibility.hide();

    rig.source.raiseAll([for (var i = 0; i < 1000; i++) buildReport()]);
    await pumpEventQueue();
    expect(rig.queue.unsent, hasLength(1));
    expect(store.calls, hasLength(1));

    rig.visibility.show();
    await pumpEventQueue();
    await rig.raise('StateError');

    expect(rig.sender.sentNames, [
      ['StateError'],
    ]);
    expect(rig.queue.unsent, isEmpty);
  });

  test('#543 AC-30: after 20 different failures were recorded and delivered, '
      'a 21st is not recorded', () async {
    final rig = await CrashReportsRig.started();
    rig.source.raiseAll(differentReports(20));
    await pumpEventQueue();
    expect(rig.queue.unsent, isEmpty);
    final requestCount = rig.sender.requests.length;

    await rig.raise('TooLate');

    expect(rig.queue.unsent, isEmpty);
    expect(rig.sender.requests, hasLength(requestCount));
  });

  test('#543 AC-31: a failure an earlier run saved is sent once when it '
      'happens again first', () async {
    final rig = CrashReportsRig(savedReports([buildReport()]));
    rig.source.raise(buildReport());
    await pumpEventQueue();

    expect(rig.sender.sentNames, [
      ['StateError'],
    ]);
  });

  for (final saved in ['not JSON', '{"reports": 3}', '[]', '{}']) {
    test('#543 AC-32: a saved queue of $saved is empty, and new errors are '
        'sent', () async {
      final rig = await CrashReportsRig.started(
        InMemoryPreferenceStore({PreferenceReportStore.key: saved}),
      );
      expect(rig.sender.requests, isEmpty);

      await rig.raise('StateError');

      expect(rig.sender.sentNames, [
        ['StateError'],
      ]);
    });
  }

  test('#543 AC-32: a saved queue that fails to read is empty, and new errors '
      'are sent', () async {
    final rig = await CrashReportsRig.started(
      savedReports([buildReport(name: 'Unreadable')])
        ..failingReads.add(PreferenceReportStore.key),
    );

    await rig.raise('StateError');

    expect(rig.sender.sentNames, [
      ['StateError'],
    ]);
  });

  test(
    '#543 AC-33: when every save fails, an error is still sent once',
    () async {
      final rig = await CrashReportsRig.started(
        InMemoryPreferenceStore()..failWrites = true,
      );

      await rig.raise('StateError');

      expect(rig.sender.requests, hasLength(1));
      expect(rig.queue.unsent, isEmpty);
    },
  );

  test('closing stops recording and lets the source go', () async {
    final rig = CrashReportsRig(savedReports([buildReport()]))..close();
    await pumpEventQueue();

    expect(rig.source.isDisposed, isTrue);
    expect(rig.visibility.isDisposed, isTrue);
    expect(rig.playback.isListenedTo, isFalse);
    expect(rig.sender.requests, isEmpty);
  });
}
