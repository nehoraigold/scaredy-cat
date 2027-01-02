import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/ui/settings/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/usage_data_row.dart';

import '../fakes/earlier_run.dart';
import '../fakes/held_read_preference_store.dart';
import '../fakes/held_write_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import '../ui/screens/end_movie_harness.dart' show playbackOf;
import '../ui/settings/crash_reports_harness.dart';
import '../ui/settings/usage_data_harness.dart';

const _crashReports = CrashReportsPreference.key;

final _saveError = find.text(SettingsSaveErrorCard.message.text);

void main() {
  for (final (stored, sent) in [
    (null, <String>[]),
    (true, ['earlier']),
    (false, <String>[]),
  ]) {
    testWidgets('#573 AC-6: nothing is sent or deleted until the saved choice '
        'is read; with $stored saved, $sent are then sent', (tester) async {
      final store = HeldReadPreferenceStore(
        UsageDataPreference.key,
        usageLeftByEarlierRun(['earlier'], isOn: stored),
      );
      final usage = UsageDataApp(store);
      await usage.app.pump(tester);
      await tester.pumpAndSettle();
      expect(usage.sender.requests, isEmpty);
      expect(await usage.savedEvents(), ['earlier']);

      store.release();
      await tester.pumpAndSettle();

      expect(usage.sentEvents, sent);
      expect(store.containsKey(PreferenceReportStore.usageKey), isFalse);
    });
  }

  testWidgets('#536 AC-20: turned on while a movie plays, only what follows is '
      'sent', (tester) async {
    final usage = UsageDataApp.left(isOn: false);
    await usage.watch(tester);
    await usage.leaveForGeneral(tester);
    await tapUsageData(tester);
    expect(usage.sender.requests, isEmpty);

    playbackOf(tester).pause();
    await tester.pumpAndSettle();

    expect(usage.sentEvents, ['paused']);
  });

  testWidgets('#536 AC-21: after a failed read it shows off, nothing is sent '
      'and old events are deleted, until it is turned on', (tester) async {
    final store = InMemoryPreferenceStore(usageLeftByEarlierRun(['earlier']))
      ..failingReads.add(UsageDataPreference.key);
    final usage = UsageDataApp(store);
    await usage.openGeneral(tester);
    await tapCrashReports(tester);
    expect(usageDataValue(tester), isFalse);
    expect(usage.sender.requests, isEmpty);
    expect(await usage.savedEvents(), isEmpty);

    await tapUsageData(tester);
    await tapCrashReports(tester);

    expect(usageDataValue(tester), isTrue);
    expect(usage.sentEvents, [_crashReports]);
  });

  testWidgets('#536 AC-23: when turning it on fails to save it goes back off '
      'with the error, and an event from meanwhile is dropped', (tester) async {
    final store = HeldWritePreferenceStore(UsageDataPreference.key);
    final usage = UsageDataApp(store)..sender.accepts = false;
    await usage.openGeneral(tester);
    await tapUsageData(tester);
    expect(usageDataValue(tester), isTrue);
    await tapCrashReports(tester);
    expect(await usage.savedEvents(), [_crashReports]);

    store.failHeld();
    await tester.pumpAndSettle();
    expect(usageDataValue(tester), isFalse);
    expect(_saveError, findsOneWidget);
    expect(await usage.savedEvents(), isEmpty);

    usage.sender
      ..accepts = true
      ..requests.clear();
    await usage.app.remount(tester);
    await tester.pumpAndSettle();
    expect(usage.sender.requests, isEmpty);
  });

  testWidgets('#536 AC-24: when turning it off fails to save it goes back on '
      'with the error, and only later events are sent', (tester) async {
    final store = HeldWritePreferenceStore(
      UsageDataPreference.key,
      usageLeftByEarlierRun(['earlier']),
    );
    final usage = UsageDataApp(store)..sender.accepts = false;
    await usage.openGeneral(tester);
    expect(await usage.savedEvents(), ['earlier']);

    await tapUsageData(tester);
    store.failHeld();
    await tester.pumpAndSettle();
    expect(usageDataValue(tester), isTrue);
    expect(_saveError, findsOneWidget);
    expect(await usage.savedEvents(), isEmpty);

    usage.sender
      ..accepts = true
      ..requests.clear();
    await tapCrashReports(tester);
    expect(usage.sentEvents, [_crashReports]);
  });

  for (final (taps, endsOn) in [(3, false), (4, true)]) {
    testWidgets('#536 AC-27: after $taps quick taps from on, the row and the '
        'saved choice are $endsOn and the earlier events are '
        'gone', (tester) async {
      final usage = UsageDataApp.left(unsent: ['earlier'])
        ..sender.accepts = false;
      await usage.openGeneral(tester);

      for (var tap = 0; tap < taps; tap++) {
        await tester.tap(find.text(UsageDataRow.title));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      usage.sender
        ..accepts = true
        ..requests.clear();

      expect(usageDataValue(tester), endsOn);
      expect(await usage.store.readBool(UsageDataPreference.key), endsOn);
      expect(usage.store.containsKey(PreferenceReportStore.usageKey), isFalse);
      await tapCrashReports(tester);
      expect(usage.sentEvents, [if (endsOn) _crashReports]);
    });
  }

  testWidgets('#536 AC-28: with off saved, events left by an earlier run are '
      'deleted at launch and never sent', (tester) async {
    final usage = UsageDataApp.left(isOn: false, unsent: ['earlier']);

    await usage.app.pump(tester);
    await tester.pumpAndSettle();

    expect(usage.store.containsKey(PreferenceReportStore.usageKey), isFalse);
    expect(usage.sender.requests, isEmpty);
  });

  testWidgets('#536 AC-41: after a restart each action is still one event, '
      'and closing the app throws nothing', (tester) async {
    final usage = UsageDataApp.left();
    await usage.watch(tester);
    await usage.app.unmount(tester);
    expect(tester.takeException(), isNull);
    expect(await usage.savedEvents(), ['started']);

    usage.sender.accepts = false;
    await usage.app.pump(tester);
    await tester.pumpAndSettle();
    await usage.leaveForGeneral(tester);
    await tapCrashReports(tester);
    playbackOf(tester).pause();
    await tester.pumpAndSettle();

    expect(await usage.savedEvents(), ['started', _crashReports, 'paused']);
    await usage.app.unmount(tester);
    expect(tester.takeException(), isNull);
  });
}
