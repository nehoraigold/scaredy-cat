import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';

import '../fakes/earlier_run.dart';
import '../fakes/in_memory_preference_store.dart';
import '../ui/settings/crash_reports_harness.dart';
import '../ui/settings/usage_data_harness.dart';
import '../ui/timer_harness.dart';

const _crashReports = CrashReportsPreference.key;

UsageDataApp _app({required bool usage, required bool crashes}) => UsageDataApp(
  InMemoryPreferenceStore({
    ...usageLeftByEarlierRun([], isOn: usage),
    ...leftByEarlierRun([], isOn: crashes),
  }),
);

/// Leaves an error and a saved setting unsent, offline, with General open.
Future<UsageDataApp> _withBothUnsent(WidgetTester tester) async {
  final usage = UsageDataApp(
    InMemoryPreferenceStore(usageLeftByEarlierRun(['earlier'])),
  )..sender.accepts = false;
  await usage.openGeneral(tester);
  await usage.raise(tester, 'AnError');
  usage.sender.requests.clear();
  return usage;
}

Future<void> _goOnline(WidgetTester tester, UsageDataApp usage) async {
  usage.sender
    ..accepts = true
    ..requests.clear();
  await usage.app.remount(tester);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, isUsageOn, events, failures) in [
    ('Usage data', true, ['started', 'paused'], <String>[]),
    ('Crash reports', false, <String>[], ['AnError']),
  ]) {
    testWidgets('#536 AC-30: with only $name on, only that is '
        'sent', (tester) async {
      final usage = _app(usage: isUsageOn, crashes: !isUsageOn);
      await usage.watch(tester);
      await tapPlaybackControl(tester);
      await usage.raise(tester, 'AnError');

      expect(usage.sentEvents, events);
      expect(usage.sentFailures, failures);
    });
  }

  testWidgets('#536 AC-31: turning Usage data off keeps the crash '
      'report', (tester) async {
    final usage = await _withBothUnsent(tester);

    await tapUsageData(tester);
    await _goOnline(tester, usage);

    expect(usage.sentFailures, ['AnError']);
    expect(usage.sentEvents, isEmpty);
  });

  testWidgets('#536 AC-31: turning Crash reports off keeps the usage events '
      'and adds one', (tester) async {
    final usage = await _withBothUnsent(tester);

    await tapCrashReports(tester);
    await _goOnline(tester, usage);

    expect(usage.sentFailures, isEmpty);
    expect(usage.sentEvents, ['earlier', _crashReports]);
  });

  testWidgets('#536 AC-32: a crash report and usage events are never in one '
      'request', (tester) async {
    final usage = await _withBothUnsent(tester);

    await _goOnline(tester, usage);

    expect(
      usage.sender.sentNames,
      unorderedEquals([
        ['AnError'],
        ['earlier'],
      ]),
    );
  });
}
