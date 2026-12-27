import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';

import '../fakes/scare_at.dart';
import '../fakes/three_scare_movie.dart';
import 'screens/policy_movie_harness.dart';
import 'spoiler_free_harness.dart';

const _script = [
  Duration.zero,
  Duration(seconds: 30),
  Duration(minutes: 1),
  Duration(minutes: 2),
];

/// Plays the #108 clock script and returns every alert and vibration.
Future<(List<JumpScare>, int)> _runScript(
  WidgetTester tester, {
  required bool isSpoilerFree,
}) async {
  // A fresh app each run, so the second one doesn't inherit the first's
  // routes.
  await tester.pumpWidget(const SizedBox());
  final app = await watchWithSpoilerFree(
    tester,
    threeScareMovie,
    isSpoilerFree: isSpoilerFree,
  );
  for (final at in _script) {
    app.clock.tickAt(at);
    await tester.pumpAndSettle();
  }
  return (app.alert.warned, app.hapticDevice.vibrations);
}

const _revealNothing = ScareVisibility(
  countdown: false,
  intensity: false,
  description: false,
  count: false,
  futureTimestamps: false,
);

void main() {
  testWidgets('AC-38: alerts and vibrations are identical in both modes', (
    tester,
  ) async {
    final (onAlerts, onVibrations) = await _runScript(
      tester,
      isSpoilerFree: true,
    );
    final (offAlerts, offVibrations) = await _runScript(
      tester,
      isSpoilerFree: false,
    );

    expect(onAlerts, threeScareMovie.jumpScares);
    expect(offAlerts, onAlerts);
    expect(offVibrations, onVibrations);
  });

  testWidgets('AC-39: a policy that hides everything still alerts', (
    tester,
  ) async {
    final app = PolicyMovieHarness(
      threeScareMovie,
      const ScareVisibilityPolicy(
        prep: _revealNothing,
        playback: _revealNothing,
        prepListStartsExpanded: false,
      ),
    );
    await app.pump(tester);

    await app.startAt(tester, Duration.zero);
    app.clock.tickAt(seconds(31));
    await tester.pumpAndSettle();

    expect(app.alert.warned, [threeScareMovie.jumpScares.first]);
  });
}
