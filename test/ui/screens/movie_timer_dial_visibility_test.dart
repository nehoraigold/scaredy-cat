import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/application/warnings/preferred_scare_warnings.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';

import '../../fakes/fake_app_use.dart';
import '../../fakes/fake_playback_clock.dart';
import '../../fakes/recording_jump_scare_alert.dart';
import '../../fakes/recording_tap_feedback.dart';
import '../../fakes/scare_at.dart';
import '../../fakes/skipped_warning_check_builder.dart';
import '../components/component_harness.dart';
import 'next_scare_harness.dart';
import 'timer_ring_harness.dart' show inReadout, ringPainter;

const _noCountdown = TimerVisibility(
  showsCountdown: false,
  showsIntensity: true,
  showsDescription: true,
  showsScareTimes: true,
  showsNextScareWhileHeld: true,
);

/// The dial alone over a running [threeScares], whose first scare is
/// described by [first], with the clock that moves it.
Future<FakePlaybackClock> _pumpDial(
  WidgetTester tester,
  TimerVisibility visibility, {
  String first = doorSlams,
}) async {
  final selection = MovieSelection();
  addTearDown(selection.dispose);
  final clock = FakePlaybackClock();
  final playback = PlaybackController(
    selection: selection,
    clock: clock,
    warnings: PreferredScareWarnings(
      alert: RecordingJumpScareAlert(),
      leadTime: const AlwaysStoppedAnimation(Duration.zero),
      scareFilter: const AlwaysStoppedAnimation(ScareFilter.all),
      skippedWarnings: buildSkippedWarningCheck(),
    ),
  );
  addTearDown(playback.dispose);
  selection.select(threeScares(first: first));
  playback.start();
  await pumpComponent(
    tester,
    ChangeNotifierProvider(
      create: (_) => PlaybackDragController(
        playback: playback,
        feedback: RecordingTapFeedback(),
        appUse: FakeAppUse(),
      ),
      child: ListenableBuilder(
        listenable: playback,
        builder: (_, _) => MovieTimerDial(playback, visibility: visibility),
      ),
    ),
  );
  return clock;
}

void main() {
  for (final type in [true, false]) {
    for (final description in [true, false]) {
      testWidgets('#108 AC-3: type $type and description $description: only '
          'those are built', (tester) async {
        await _pumpDial(
          tester,
          TimerVisibility(
            showsCountdown: true,
            showsIntensity: type,
            showsDescription: description,
            showsScareTimes: true,
            showsNextScareWhileHeld: true,
          ),
        );

        expectDetails(
          tester,
          icon: type ? JumpScareType.minor : null,
          description: description ? doorSlams : null,
        );
      });
    }
  }

  for (final blank in ['', '  \n']) {
    testWidgets('#108 AC-9: a blank description builds no text', (
      tester,
    ) async {
      await _pumpDial(tester, _noCountdown, first: blank);

      expectDetails(tester, icon: JumpScareType.minor, description: null);
    });
  }

  testWidgets('#108 AC-4: without the countdown, neither the number nor its '
      'words show, and the rest of the ring is as before', (tester) async {
    final semantics = tester.ensureSemantics();
    final clock = await _pumpDial(tester, _noCountdown);

    for (final (second, label, isImminent) in [
      (10, PlaybackPhaseLabel.next, false),
      (25, PlaybackPhaseLabel.imminent, true),
    ]) {
      clock.tickAt(seconds(second));
      await tester.pumpAndSettle();

      expect(
        inReadout(find.textContaining(RegExp(r'^\d+:\d\d$'))),
        findsNothing,
      );
      expect(
        find.semantics.byLabel(RegExp('seconds? to the next')),
        findsNothing,
      );
      expect(find.text(label), findsOneWidget);
      expect(find.text('Elapsed 0:00:$second'), findsOneWidget);
      expect(ringPainter(tester).isImminent, isImminent);
    }
    semantics.dispose();
  });

  testWidgets('#108 AC-4: with the countdown, both show', (tester) async {
    final semantics = tester.ensureSemantics();
    final clock = await _pumpDial(
      tester,
      const TimerVisibility(
        showsCountdown: true,
        showsIntensity: false,
        showsDescription: false,
        showsScareTimes: false,
        showsNextScareWhileHeld: false,
      ),
    );
    clock.tickAt(seconds(10));
    await tester.pumpAndSettle();

    expect(inReadout(find.text('00:20')), findsOneWidget);
    expect(find.semantics.byLabel('20 seconds to the next scare'), findsOne);
    semantics.dispose();
  });
}
