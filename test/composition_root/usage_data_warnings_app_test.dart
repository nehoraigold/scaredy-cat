import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';

import '../fakes/fake_ports.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_report_sender.dart';
import '../fakes/scare_at.dart';
import '../ui/app_harness.dart';
import '../ui/components/skip_button_finders.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';

/// When each scare warned: the scare's time, and the timer's then.
typedef _Warning = (Duration scare, Duration at);

final _movie = movieWithScaresAt('Scares', [
  seconds(10),
  seconds(20),
  seconds(40),
], runtime: seconds(60));

/// A store that never finishes writing.
class _StuckReportStore implements ReportStore {
  int writes = 0;

  @override
  Future<List<DiagnosticReport>> read() async => const [];

  @override
  Future<void> write(List<DiagnosticReport> reports) {
    writes++;
    return Completer<void>().future;
  }
}

Future<void> _playTo(WidgetTester tester, AppHarness app, int second) async {
  while (app.clock.elapsed < seconds(second)) {
    app.clock.tickAt(app.clock.elapsed + seconds(1));
    await tester.pump();
  }
}

/// Plays [_movie] to its end, with a pause, a resume and a skip, over a
/// sender that never answers and [store].
Future<List<_Warning>> _warningsWith(
  WidgetTester tester, {
  required bool isUsageOn,
  required _StuckReportStore store,
}) async {
  final sender = RecordingReportSender()..holdsAnswers = true;
  final app = AppHarness(
    [_movie],
    preferenceStore: InMemoryPreferenceStore({
      UsageDataPreference.key: isUsageOn,
    }),
  )..diagnostics = FakePorts.diagnostics(usageStore: store, sender: sender);
  final warnings = <_Warning>[];
  app.alert.onWarn = (scare) => warnings.add((scare.time, app.clock.elapsed));
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);

  await _playTo(tester, app, 8);
  await tapPlaybackControl(tester);
  expect(sender.requests, hasLength(isUsageOn ? 1 : 0));
  await tapPlaybackControl(tester);
  await _playTo(tester, app, 14);
  await skipBy(tester, 5);
  await _playTo(tester, app, 60);
  await app.unmount(tester);
  return warnings;
}

void main() {
  testWidgets('#536 AC-40: with a sender that never answers and a store that '
      'never finishes, each scare warns once and as on time as with Usage '
      'data off', (tester) async {
    final stuck = _StuckReportStore();
    final withUsage = await _warningsWith(
      tester,
      isUsageOn: true,
      store: stuck,
    );
    final without = await _warningsWith(
      tester,
      isUsageOn: false,
      store: _StuckReportStore(),
    );

    expect(stuck.writes, 1, reason: 'the first write is still running');
    expect(withUsage, without);
    expect(withUsage.map((warning) => warning.$1), [
      seconds(10),
      seconds(20),
      seconds(40),
    ]);
  });
}
