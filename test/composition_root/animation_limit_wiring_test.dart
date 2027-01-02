import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_phone_animation_limit.dart';
import '../fakes/sample_movies.dart';
import '../ui/app_harness.dart';
import 'startup_harness.dart';

const _apply = AnimationLimitCall.apply;
const _lift = AnimationLimitCall.lift;

/// The calls the app main() runs makes, launched with [saved] choices.
Future<List<AnimationLimitCall>> _callsAtLaunch(
  WidgetTester tester,
  Map<String, Object> saved,
) async {
  final app = StartupHarness(
    bundledMovies: MoviePayloads.twoMovies,
    savedPreferences: saved,
  );
  await app.start(tester);
  return app.animationLimit.calls;
}

Future<AppHarness> _pump(
  WidgetTester tester,
  InMemoryPreferenceStore store,
) async {
  final app = AppHarness(SampleMovies.two, preferenceStore: store);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('#555 AC-16: with Off saved, the launched app ends with the '
      'limit lifted', (tester) async {
    final calls = await _callsAtLaunch(tester, {
      ReduceMotionPreference.key: false,
    });

    expect(calls.last, _lift);
  });

  for (final saved in [
    <String, Object>{},
    {ReduceMotionPreference.key: true},
  ]) {
    testWidgets('#555 AC-16: with $saved saved, the launched app only applies '
        'the limit', (tester) async {
      final calls = await _callsAtLaunch(tester, saved);

      expect(calls, isNotEmpty);
      expect(calls, everyElement(_apply));
    });
  }

  for (final (saved, picked, expected) in [
    (null, false, [_lift, _apply]),
    (false, true, [_apply, _lift]),
  ]) {
    testWidgets('#555 AC-17: with $saved saved, picking $picked ends as it was '
        'when the save fails', (tester) async {
      final app = await _pump(
        tester,
        InMemoryPreferenceStore({ReduceMotionPreference.key: ?saved}),
      );
      app.preferenceStore.failWrites = true;
      app.animationLimit.calls.clear();
      final preference = tester
          .element(find.byType(MaterialApp))
          .read<ReduceMotionPreference>();

      await expectLater(
        preference.choose(value: picked),
        throwsA(isA<PreferenceWriteFailure>()),
      );

      expect(app.animationLimit.calls, expected);
    });
  }

  testWidgets('#555 AC-18: when the saved choice can\'t be read, the limit is '
      'applied and never lifted', (tester) async {
    final store = InMemoryPreferenceStore({ReduceMotionPreference.key: false})
      ..failReads = true;
    final app = await _pump(tester, store);

    expect(app.animationLimit.calls, isNotEmpty);
    expect(app.animationLimit.calls, everyElement(_apply));
  });
}
