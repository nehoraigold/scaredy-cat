import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer_scare_type.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/scare_at.dart';
import '../components/adjust_time_row_finders.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_ring_harness.dart' show mockupSize;

final _anyDetail = RegExp(
  'Minor|Major|$doorSlams|$ghostInMirror|$somethingMoves',
);

void main() {
  for (final spoilerFree in [false, true]) {
    testWidgets('#108 AC-14, #460 AC-19: ${spoilerFree ? 'on' : 'off'}, no '
        'type, description or fade shows after the last scare', (tester) async {
      final semantics = tester.ensureSemantics();
      await startTimerAt(tester, 90, spoilerFree: spoilerFree);

      expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
      expectNoDetails(tester);
      expect(find.byType(BottomFade), findsNothing);
      expect(find.semantics.byLabel(_anyDetail), findsNothing);
      semantics.dispose();
    });
  }

  testWidgets('#108 AC-15, #460 AC-20: finished, no type or description '
      'shows, and the ring is centered', (tester) async {
    final app = await startTimerAt(tester, 0);
    useSurface(tester, mockupSize, textScale: 1);
    await tickToSecond(tester, app, 180);

    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    expect(find.byType(TimerScareType), findsNothing);
    expect(find.byType(NextScareDetails), findsNothing);
    expect(find.byType(BottomFade), findsNothing);
    final ring = tester.getRect(find.byType(TimerRing));
    final header = tester.getRect(find.byType(ScreenHeader));
    final button = tester.getRect(find.byType(PrimaryActionButton));
    expect(ring.size, const Size.square(AppSizes.timerRing));
    expect(ring.top - header.bottom, closeTo(button.top - ring.bottom, 0.5));
  });

  testWidgets('#108 AC-16, #460 AC-25: under Major only the details follow '
      'the countdown, and back to All mid-movie, with the ring in place', (
    tester,
  ) async {
    await startTimerAt(tester, 10, majorOnly: true);
    final ring = tester.getRect(find.byType(TimerRing));
    expect(find.text('00:50'), findsOneWidget);
    expectDetails(
      tester,
      icon: JumpScareType.major,
      description: ghostInMirror,
    );

    final filter = tester
        .element(find.byType(MaterialApp))
        .read<ScareFilterPreference>();
    await filter.chooseFilter(ScareFilter.all);
    await tester.pumpAndSettle();

    expect(find.text('00:20'), findsOneWidget);
    expectDetails(tester, icon: JumpScareType.minor, description: doorSlams);
    expect(tester.getRect(find.byType(TimerRing)), ring);
  });

  testWidgets('#108 AC-16, #460 AC-19: under Major only with only minor '
      'scares left, no type or description shows', (tester) async {
    await startTimerAt(
      tester,
      40,
      majorOnly: true,
      movie: movieOfScares([
        (30, ghostInMirror, JumpScareType.major),
        (60, doorSlams, JumpScareType.minor),
      ]),
    );

    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expectNoDetails(tester);
    expect(find.byType(BottomFade), findsNothing);
  });

  testWidgets('#460 AC-19: in a movie with no runtime, no type or description '
      'shows after the last scare', (tester) async {
    await startTimerAt(
      tester,
      2,
      movie: movieWithScaresAt('Boo', [seconds(1)], description: doorSlams),
    );

    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expectNoDetails(tester);
    expect(find.byType(BottomFade), findsNothing);
  });

  testWidgets('#108 AC-17, #460 AC-24: after each quick tap the details '
      'belong to the scare the countdown runs to, and the ring stays', (
    tester,
  ) async {
    await startTimerAt(tester, 10);
    final ring = tester.getRect(find.byType(TimerRing));
    final [back, _, _, forward] = adjustLabels;

    for (final (tap, countdown, icon, description) in [
      (find.text(forward), '00:20', JumpScareType.major, ghostInMirror),
      (find.text(back), '00:20', JumpScareType.minor, doorSlams),
      (find.byType(PlaybackControl), '00:20', JumpScareType.minor, doorSlams),
      (find.text(forward), '00:20', JumpScareType.major, ghostInMirror),
      (
        find.byType(PlaybackControl),
        '00:20',
        JumpScareType.major,
        ghostInMirror,
      ),
      (find.text(back), '00:20', JumpScareType.minor, doorSlams),
    ]) {
      await tester.tap(tap);
      await tester.pump();

      expect(find.text(countdown), findsOneWidget);
      expectDetails(tester, icon: icon, description: description);
      expect(tester.getRect(find.byType(TimerRing)), ring);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('#108 AC-17, #460 AC-24: going past the last scare and back '
      'brings the details back, down to the first scare at 0:00', (
    tester,
  ) async {
    await startTimerAt(tester, 80);
    final ring = tester.getRect(find.byType(TimerRing));
    await tester.tap(find.text(adjustLabels[2]));
    await tester.pump();
    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expectNoDetails(tester);
    expect(tester.getRect(find.byType(TimerRing)), ring);

    for (final (icon, description) in [
      (null, somethingMoves),
      (JumpScareType.major, ghostInMirror),
      (JumpScareType.minor, doorSlams),
      (JumpScareType.minor, doorSlams),
    ]) {
      await tester.tap(find.text(adjustLabels.first));
      await tester.pump();

      expectDetails(tester, icon: icon, description: description);
      expect(tester.getRect(find.byType(TimerRing)), ring);
    }
    expect(find.text('Elapsed 0:00:00'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
