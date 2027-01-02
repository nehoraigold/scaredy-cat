import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/ui/settings/settings_save_error_card.dart';

import '../../fakes/earlier_run.dart';
import '../../fakes/held_read_preference_store.dart';
import '../../fakes/report_builder.dart';
import 'crash_reports_harness.dart';

final _saveError = find.text(SettingsSaveErrorCard.message.text);

/// Opens General over [store], whose choice isn't read yet, and taps the row
/// while saving fails.
Future<CrashReportsSettings> _failTapBeforeRead(
  WidgetTester tester,
  HeldReadPreferenceStore store,
) async {
  final settings = CrashReportsSettings(store);
  await settings.openGeneral(tester);
  expect(crashReportsValue(tester), isTrue, reason: 'the default until read');

  store.failWrites = true;
  await tapCrashReports(tester);
  store.failWrites = false;
  return settings;
}

void main() {
  testWidgets('#557 AC-1: with off saved, a tap before the read that fails to '
      'save leaves the row off, and nothing is sent', (tester) async {
    final store = HeldReadPreferenceStore(
      CrashReportsPreference.key,
      leftByEarlierRun([buildReport(name: 'Earlier')], isOn: false),
    );
    final settings = await _failTapBeforeRead(tester, store);
    expect(crashReportsValue(tester), isFalse);
    expect(_saveError, findsOneWidget);
    await settings.raise(tester, 'WhileUnknown');
    expect(settings.sender.requests, isEmpty);

    store.release();
    await tester.pumpAndSettle();
    await settings.raise(tester, 'Later');

    expect(crashReportsValue(tester), isFalse);
    expect(_saveError, findsOneWidget);
    expect(settings.sender.requests, isEmpty);
    expect(settings.hasSavedQueue, isFalse);
  });

  for (final stored in [true, null]) {
    testWidgets('#557 AC-2: with $stored saved, a tap before the read that '
        'fails to save shows off until the read, then on, and only later '
        'errors are sent', (tester) async {
      final store = HeldReadPreferenceStore(
        CrashReportsPreference.key,
        leftByEarlierRun([], isOn: stored),
      );
      final settings = await _failTapBeforeRead(tester, store);
      expect(crashReportsValue(tester), isFalse);
      expect(_saveError, findsOneWidget);
      await settings.raise(tester, 'WhileUnknown');
      expect(settings.sender.requests, isEmpty);

      store.release();
      await tester.pumpAndSettle();
      expect(crashReportsValue(tester), isTrue);
      expect(_saveError, findsOneWidget);
      await settings.raise(tester, 'Later');

      expect(settings.sender.sentNames, [
        ['Later'],
      ]);
    });
  }
}
