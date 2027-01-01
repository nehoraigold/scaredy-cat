import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_scare_type.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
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
    expect(ring.size, const Size.square(AppTimerLayout.timerRing));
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
    Future<void> forward() => skipBy(tester, 30);
    Future<void> back() => skipBy(tester, -30);
    Future<void> playPause() async {
      await tester.tap(find.byType(PlaybackControl));
      await tester.pump();
    }

    for (final (act, icon, description) in [
      (forward, JumpScareType.major, ghostInMirror),
      (back, JumpScareType.minor, doorSlams),
      (playPause, JumpScareType.minor, doorSlams),
      (forward, JumpScareType.major, ghostInMirror),
      (playPause, JumpScareType.major, ghostInMirror),
      (back, JumpScareType.minor, doorSlams),
    ]) {
      await act();

      expect(find.text('00:20'), findsOneWidget);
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
    await skipBy(tester, 15);
    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expectNoDetails(tester);
    expect(tester.getRect(find.byType(TimerRing)), ring);

    for (final (offset, icon, description) in [
      (-30, null, somethingMoves),
      (-30, JumpScareType.major, ghostInMirror),
      (-30, JumpScareType.minor, doorSlams),
      (-5, JumpScareType.minor, doorSlams),
    ]) {
      await skipBy(tester, offset);

      expectDetails(tester, icon: icon, description: description);
      expect(tester.getRect(find.byType(TimerRing)), ring);
    }
    expect(find.text('Elapsed 0:00:00'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
