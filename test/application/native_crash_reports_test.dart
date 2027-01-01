import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';

import '../fakes/held_read_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_builder.dart';
import 'crash_reports_rig.dart';

void main() {
  test('#544 AC-1: a crash is sent once, as a crash', () async {
    final rig = await CrashReportsRig.started();

    await rig.crash('signal 11');

    final sent = rig.sender.requests.single.single;
    expect(sent.kind, DiagnosticKind.crash);
    expect(sent.name, 'signal 11');
    expect(rig.queue.unsent, isEmpty);
  });

  test('#544 AC-1: a crash waits while a movie plays, and is sent once '
      'playback stops', () async {
    final rig = await CrashReportsRig.started();
    rig.playback.play();

    await rig.crash('signal 11');
    rig.playback.tick();
    await pumpEventQueue();
    expect(rig.sender.requests, isEmpty);

    rig.playback.pause();
    await pumpEventQueue();
    expect(rig.sender.sentNames, [
      ['signal 11'],
    ]);
  });

  test('#544 AC-2: a crash not sent is sent at the next start, with the same '
      'fields', () async {
    final store = InMemoryPreferenceStore();
    final offline = await CrashReportsRig.started(store);
    offline.sender.accepts = false;
    final crash = buildCrash(
      notBefore: offline.wallClock.current,
      frames: ['Runner (A1:4096)', 'libsystem_c.dylib'],
      build: const BuildInfo(versionName: '1.2.3', buildNumber: 7),
    );
    offline.crashes.handOver(crash);
    await pumpEventQueue();
    offline.close();

    final online = await CrashReportsRig.started(store);

    final sent = online.sender.requests.single.single;
    expect(sent.signature, crash.report.signature);
    expect(sent.platform, crash.report.platform);
    expect(sent.build, crash.report.build);
    expect(await online.savedQueue(), isNull);
  });

  for (final isOn in [null, true, false]) {
    test('#544 AC-3: with $isOn saved, crashes are asked for only once the '
        'choice is read', () async {
      final store = HeldReadPreferenceStore(CrashReportsPreference.key, {
        CrashReportsPreference.key: ?isOn,
      });
      final rig = await CrashReportsRig.started(store);
      expect(rig.crashes.isListenedTo, isFalse);
      expect(rig.sender.requests, isEmpty);

      store.release();
      await pumpEventQueue();

      expect(rig.crashes.isListenedTo, isTrue);
    });
  }

  test('#544 AC-11: two crashes with the same signature are queued '
      'once', () async {
    final rig = await CrashReportsRig.started();
    rig.visibility.hide();

    await rig.crash('signal 11');
    await rig.crash('signal 11');
    await rig.crash('signal 6');

    expect(namesOf(rig.queue.unsent), ['signal 11', 'signal 6']);
  });

  test('#544 AC-11: crashes and errors share the limits per run and per '
      'queue', () async {
    final rig = await CrashReportsRig.started();
    rig.visibility.hide();
    rig.source.raiseAll(differentReports(15));
    for (var signal = 1; signal <= 10; signal++) {
      await rig.crash('signal $signal');
    }
    expect(rig.queue.unsent, hasLength(20));

    rig.visibility.show();
    await pumpEventQueue();
    await rig.crash('signal 30');

    expect(rig.sender.requests.single, hasLength(20));
    expect(rig.queue.unsent, isEmpty);
  });

  test('#544 AC-12: disposing before the reads finish disposes the source, '
      'which is never listened to', () async {
    final store = HeldReadPreferenceStore(CrashReportsPreference.key);
    final rig = await CrashReportsRig.started(store);

    rig.close();
    store.release();
    await pumpEventQueue();

    expect(rig.crashes.isDisposed, isTrue);
    expect(rig.crashes.isListenedTo, isFalse);
  });

  test('#544 AC-12: after disposing, a late crash is neither queued nor '
      'sent', () async {
    final rig = await CrashReportsRig.started();

    rig.close();
    await rig.crash('signal 11');

    expect(rig.crashes.isDisposed, isTrue);
    expect(rig.queue.unsent, isEmpty);
    expect(rig.sender.requests, isEmpty);
  });
}
