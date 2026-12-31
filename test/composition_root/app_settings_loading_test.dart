import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/ui/app_shell.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/read_recording_preference_store.dart';
import '../fakes/sample_movies.dart';
import '../ui/app_harness.dart';

final _savedLeadSeconds = WarningLeadTime.tenSeconds.duration.inSeconds;
final _savedTestResult = WarningTestResult.values
    .firstWhere((result) => result != WarningTestResult.notTested)
    .name;

Future<InMemoryPreferenceStore> _storeWithEverySettingSaved() async {
  final store = InMemoryPreferenceStore();
  for (final key in [
    ReduceMotionPreference.key,
    ScareFilterPreference.key,
    SpoilerFreePreference.key,
    KeepScreenOnPreference.key,
    WarningTestOfferDismissal.key,
  ]) {
    await store.writeBool(key, value: true);
  }
  await store.writeInt(WarningLeadTimePreference.key, value: _savedLeadSeconds);
  await store.writeString(
    WarningTestResultPreference.key,
    value: _savedTestResult,
  );
  return store;
}

/// Never calls load() itself, because the provider must have started it.
Future<Object?> _choiceOf<T extends StoredChoice<Object>>(
  WidgetTester tester,
) async {
  final setting = tester.element(find.byType(AppShell)).read<T>();
  await tester.pump();
  return setting.choice;
}

void main() {
  testWidgets('#494 AC-5: each setting, read by its own type, holds its saved '
      'value', (tester) async {
    final store = await _storeWithEverySettingSaved();
    await AppHarness(SampleMovies.two, preferenceStore: store).pump(tester);

    expect(await _choiceOf<ReduceMotionPreference>(tester), isTrue);
    expect(await _choiceOf<ScareFilterPreference>(tester), isTrue);
    expect(await _choiceOf<SpoilerFreePreference>(tester), isTrue);
    expect(await _choiceOf<KeepScreenOnPreference>(tester), isTrue);
    expect(await _choiceOf<WarningTestOfferDismissal>(tester), isTrue);
    expect(
      await _choiceOf<WarningLeadTimePreference>(tester),
      _savedLeadSeconds,
    );
    expect(
      await _choiceOf<WarningTestResultPreference>(tester),
      _savedTestResult,
    );
  });

  testWidgets('#494 AC-6: at launch the app reads only the settings it needs '
      'on Movies', (tester) async {
    final store = ReadRecordingPreferenceStore();
    await AppHarness(SampleMovies.two, preferenceStore: store).pump(tester);
    await tester.pumpAndSettle();

    expect(
      store.readKeys,
      containsAll([
        ReduceMotionPreference.key,
        SpoilerFreePreference.key,
        WarningLeadTimePreference.key,
        ScareFilterPreference.key,
        KeepScreenOnPreference.key,
      ]),
    );
    expect(store.readKeys, isNot(contains(WarningTestResultPreference.key)));
    expect(store.readKeys, isNot(contains(WarningTestOfferDismissal.key)));
  });
}
