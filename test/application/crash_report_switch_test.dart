import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_builder.dart';
import 'crash_reports_rig.dart';

/// Lets [store] finish its waiting writes, oldest first, until none wait.
Future<void> _finishWrites(GatedPreferenceStore store) async {
  for (var done = 0; done < store.pendingWrites.length; done++) {
    store.pendingWrites[done].complete();
    await pumpEventQueue();
  }
}

void main() {
  test('#543 AC-20: after a failed read nothing is recorded or sent and the '
      'saved queue is deleted, until it is turned on', () async {
    final store = savedReports([buildReport(name: 'Earlier')])
      ..failingReads.add(CrashReportsPreference.key);
    final rig = await CrashReportsRig.started(store);
    await rig.raise('WhileOff');
    expect(rig.sender.requests, isEmpty);
    expect(await rig.savedQueue(), isNull);

    await rig.turn(on: true);
    await rig.raise('WhileOn');

    expect(rig.sender.sentNames, [
      ['WhileOn'],
    ]);
  });

  test('#543 AC-22: while off nothing is stored or sent, and turning it on '
      'sends only new failures, even one seen while off', () async {
    final rig = await CrashReportsRig.started(savedReports([], isOn: false));
    await rig.raise('Repeated');
    await rig.raise('OnlyWhileOff');
    expect(rig.sender.requests, isEmpty);
    expect(await rig.savedQueue(), isNull);

    await rig.turn(on: true);
    expect(rig.sender.requests, isEmpty);
    await rig.raise('Repeated');

    expect(rig.sender.sentNames, [
      ['Repeated'],
    ]);
  });

  test('#543 AC-23: turning it off deletes unsent reports for good', () async {
    final store = InMemoryPreferenceStore();
    final rig = await CrashReportsRig.started(store);
    rig.sender.accepts = false;
    await rig.raise('Unsent');
    expect(await rig.savedQueue(), isNotNull);

    await rig.turn(on: false);
    expect(await rig.savedQueue(), isNull);

    rig.sender
      ..requests.clear()
      ..accepts = true;
    await rig.turn(on: true);
    rig.close();
    final next = await CrashReportsRig.started(store);

    expect(rig.sender.requests, isEmpty);
    expect(next.sender.requests, isEmpty);
  });

  test('#543 AC-24: a delete that failed is finished at the next launch while '
      'off', () async {
    final rig = await CrashReportsRig.started(
      savedReports([buildReport()], isOn: false),
    );

    expect(await rig.savedQueue(), isNull);
    expect(rig.sender.requests, isEmpty);
  });

  for (final (taps, isOn) in [
    ([false, true, false, true], true),
    ([false, true, false], false),
  ]) {
    test('#543 AC-25: after quick taps $taps during slow saves, the queue, the '
        'switch and the saved choice agree', () async {
      final store = GatedPreferenceStore();
      final rig = CrashReportsRig(store);
      await pumpEventQueue();
      store.pendingReads[0].complete(null);
      await pumpEventQueue();
      store.pendingReads[1].complete(null);
      await pumpEventQueue();
      rig.sender.accepts = false;
      await rig.raise('BeforeTaps');

      for (final tap in taps) {
        rig.preference.choose(value: tap).ignore();
      }
      await _finishWrites(store);

      expect(rig.preference.isOn, isOn);
      expect(rig.queue.unsent, isEmpty);
      expect(store.written.whereType<bool>().last, isOn);
      // The switch saves a bool, and the crash cutoff a number.
      final queueWrites = store.written.whereType<String?>();
      expect(queueWrites.last, isNull, reason: 'the last write is a delete');
    });
  }

  test('#543 AC-27: a failed save when turning it off leaves it on, and later '
      'errors are sent', () async {
    final store = InMemoryPreferenceStore();
    final rig = await CrashReportsRig.started(store);
    store.failWrites = true;

    await expectLater(
      rig.preference.choose(value: false),
      throwsA(isA<PreferenceWriteFailure>()),
    );
    await rig.raise('Later');

    expect(rig.preference.isOn, isTrue);
    expect(rig.sender.sentNames, [
      ['Later'],
    ]);
  });

  test('#543 AC-27: a failed save when turning it on leaves it off, and '
      'nothing recorded in between is kept or sent', () async {
    final store = savedReports([], isOn: false)..failWrites = true;
    final rig = await CrashReportsRig.started(store);
    rig.visibility.hide();

    final choosing = rig.preference.choose(value: true);
    rig.source.raise(buildReport(name: 'InBetween'));
    await expectLater(choosing, throwsA(isA<PreferenceWriteFailure>()));
    rig.visibility.show();
    await rig.raise('Later');

    expect(rig.preference.isOn, isFalse);
    expect(rig.queue.unsent, isEmpty);
    expect(rig.sender.requests, isEmpty);
  });
}
