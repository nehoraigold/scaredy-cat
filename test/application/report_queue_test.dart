import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/report_queue.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_report_store.dart';
import '../fakes/report_builder.dart';

void main() {
  late InMemoryReportStore store;
  late ReportQueue queue;
  late int newReportCalls;

  ReportQueue queueOver(List<DiagnosticReport> saved) {
    store = InMemoryReportStore(saved);
    return ReportQueue(store)..onNewReports = () => newReportCalls++;
  }

  setUp(() {
    newReportCalls = 0;
    queue = queueOver(const []);
  });

  test('an added report waits, is saved and is announced', () async {
    final report = buildReport();

    queue.add(report);
    await pumpEventQueue();

    expect(queue.unsent, [report]);
    expect(store.saved, [report]);
    expect(newReportCalls, 1);
  });

  test('#543 AC-25: a delete waits for a save that is still running, so a slow '
      'save never brings reports back', () async {
    final slowStore = GatedPreferenceStore();
    ReportQueue(PreferenceReportStore(slowStore))
      ..add(buildReport())
      ..clear();
    await pumpEventQueue();
    expect(slowStore.written, [isA<String>()]);

    slowStore.pendingWrites.single.complete();
    await pumpEventQueue();

    expect(slowStore.written, [isA<String>(), null]);
  });

  test('#543 AC-26: a clear during a load drops the loaded reports', () async {
    queue = queueOver([buildReport()]);

    final loading = queue.load();
    queue.clear();
    await loading;
    await pumpEventQueue();

    expect(queue.unsent, isEmpty);
    expect(store.saved, isEmpty);
    expect(newReportCalls, 0);
  });

  test('#543 AC-26: a clear before a load wins, even while the saved reports '
      'are still being deleted', () async {
    queue = queueOver([buildReport()])..clear();

    await queue.load();

    expect(queue.unsent, isEmpty);
  });

  test('#543 AC-29: a full queue keeps its first 20 and drops the '
      'next', () async {
    final first = differentReports(20);
    first.forEach(queue.add);

    queue.add(buildReport(name: 'TooLate'));
    await pumpEventQueue();

    expect(queue.unsent, first);
    expect(store.saved, first);
    expect(newReportCalls, 20);
  });

  test('#543 AC-29: more than 20 saved reports load as the first '
      '20', () async {
    queue = queueOver(differentReports(25));

    await queue.load();

    expect(namesOf(queue.unsent), namesOf(differentReports(20)));
  });

  test('#543 AC-31: a failure saved by an earlier run and raised again is '
      'queued once', () async {
    queue = queueOver([buildReport()]);
    await queue.load();

    queue.add(buildReport());
    await pumpEventQueue();

    expect(queue.unsent, hasLength(1));
    expect(store.writeCount, 0);
    expect(newReportCalls, 1);
  });

  test('#543 AC-39: removing sent reports keeps a later one of the same '
      'failure', () async {
    final sent = buildReport();
    final later = buildReport();
    queue
      ..add(sent)
      ..clear()
      ..add(later)
      ..remove([sent]);
    await pumpEventQueue();

    expect(queue.unsent.single, same(later));
    expect(store.saved.single, same(later));
  });

  test('a failure is told apart by its kind, name, library, action and '
      'frames', () {
    for (final report in [
      buildReport(),
      buildReport(name: 'TypeError'),
      buildReport(library: 'haptics'),
      buildReport(action: 'haptics'),
      buildReport(frames: ['main (main.dart:1:2)']),
    ]) {
      queue.add(report);
    }

    expect(queue.unsent, hasLength(5));
  });
}
