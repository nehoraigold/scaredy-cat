import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/scare_at.dart';
import '../ui/pump_each_frame.dart';
import '../ui/screens/dot_drag_harness.dart';
import '../ui/screens/end_movie_harness.dart' show playbackOf;
import '../ui/screens/movie_timer_harness.dart' show phone, useSurface;
import '../ui/screens/next_scare_harness.dart';
import '../ui/screens/ring_marks_harness.dart';
import '../ui/settings/general_harness.dart';
import 'restoring_app.dart';

/// Where [markedMovie] is restored: between its major scare and its minor
/// one, far enough from both that no warning is near.
const _position = Duration(seconds: 30);

/// The app over [store], launched on [markedMovie]'s timer at [_position].
Future<void> _launchRestored(
  WidgetTester tester,
  InMemoryPreferenceStore store, {
  required bool isPlaying,
}) async {
  useSurface(tester, phone, textScale: 1);
  final app = RestoringApp(movies: [markedMovie], store: store);
  await app.save(
    movieId: markedMovie.id,
    position: _position,
    isPlaying: isPlaying,
  );
  await app.launch(tester);
}

void _expectRestored(WidgetTester tester, {required bool isPlaying}) {
  expect(elapsedLine(_position), findsOneWidget);
  expect(playbackOf(tester).isPlaying, isPlaying);
}

/// Checks the restored timer with Spoiler-free on.
void _expectHides(WidgetTester tester) {
  expectDetails(tester, icon: JumpScareType.minor, description: null);
  expectRing(tester, marks: const [], value: '30%');
  expectNothingAhead(tester);
}

/// Checks the restored timer with Spoiler-free off.
void _expectShowsAll(WidgetTester tester) {
  expectDetails(
    tester,
    icon: JumpScareType.minor,
    description: markedMovie.jumpScares[1].description,
  );
  expectRing(
    tester,
    marks: markedMovieMarks,
    value: '30%, 2 jump scares ahead',
  );
}

void _expectNoSpoiler(WidgetTester tester) {
  expectNothingAhead(tester);
  for (final scare in markedMovie.jumpScares) {
    expect(find.text(scare.description, skipOffstage: false), findsNothing);
  }
}

/// Drags the dot past the next scare and lets the system take it back, so
/// playback stays where it was.
Future<void> _expectDragShowsOnlyElapsed(WidgetTester tester) async {
  final finger = await DotFinger.hold(tester);
  for (final (turns, time) in [(0.0, '0:00:30'), (0.3, '0:01:00')]) {
    await finger.turn(turns);
    expectHeld(tester, ['Elapsed', time]);
    expectNoDetails(tester);
    _expectNoSpoiler(tester);
  }
  await finger.cancel();
}

void main() {
  for (final isPlaying in [true, false]) {
    final state = isPlaying ? 'playing' : 'paused';

    testWidgets('#523 AC-11: after an update with Spoiler-free never chosen, a '
        '$state movie comes back with no spoiler', (tester) async {
      final store = InMemoryPreferenceStore({
        KeepScreenOnPreference.key: true,
        WarningLeadTimePreference.key:
            WarningLeadTime.fiveSeconds.duration.inSeconds,
      });

      await _launchRestored(tester, store, isPlaying: isPlaying);
      await tester.pumpAndSettle();

      _expectRestored(tester, isPlaying: isPlaying);
      _expectHides(tester);
      _expectNoSpoiler(tester);
    });

    for (final stored in [null, false]) {
      testWidgets('#523 AC-17: with $stored stored, a restored $state timer '
          'hides everything until the read ends, then '
          '${stored == null ? 'still does' : 'shows it'}', (tester) async {
        final store = heldSpoilerFreeStore(stored);
        await _launchRestored(tester, store, isPlaying: isPlaying);
        _expectNoSpoiler(tester);
        await pumpEachFrame(tester, () => _expectNoSpoiler(tester));
        _expectHides(tester);
        await _expectDragShowsOnlyElapsed(tester);
        _expectHides(tester);

        store.release();
        if (stored == null) {
          await pumpEachFrame(tester, () => _expectNoSpoiler(tester));
        }
        await tester.pumpAndSettle();

        stored == null ? _expectHides(tester) : _expectShowsAll(tester);
        _expectRestored(tester, isPlaying: isPlaying);
      });
    }
  }
}
