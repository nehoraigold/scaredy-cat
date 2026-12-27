import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/next_scare_card.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/three_scare_movie.dart';
import '../app_harness.dart';
import '../expand_scare_list.dart';
import '../expect_no_spoilers.dart';
import '../spoiler_free_harness.dart';
import '../watch_movie.dart';

Future<AppHarness> _watch(WidgetTester tester) =>
    watchWithSpoilerFree(tester, threeScareMovie, isSpoilerFree: true);

Future<void> _tickTo(WidgetTester tester, AppHarness app, Duration at) async {
  app.clock.tickAt(at);
  await tester.pumpAndSettle();
}

Color? _colorOf(WidgetTester tester, String text) =>
    DefaultTextStyle.of(tester.element(find.text(text))).style.color;

ColorScheme _scheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(MovieTimerLayout))).colorScheme;

void main() {
  testWidgets('AC-22: Watch Movie removes the expanded list and header', (
    tester,
  ) async {
    await openWithSpoilerFree(tester, threeScareMovie, isSpoilerFree: true);
    await expandScareList(tester);

    await watchMovie(tester);

    expect(find.byType(JumpScareTile), findsNothing);
    expect(scareListHeader, findsNothing);
  });

  testWidgets('AC-23: at 0:00 only the countdown and intensity show', (
    tester,
  ) async {
    await _watch(tester);

    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('Minor scare'), findsOneWidget);
    expectNoSpoilers();
  });

  testWidgets('AC-24: past 0:30 the card moves to the major 1:00 scare', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickTo(tester, app, seconds(31));

    expect(find.text('Major scare'), findsOneWidget);
    expect(find.text('Minor scare'), findsNothing);
    expectNoSpoilers();
  });

  testWidgets('AC-25: under 10 s away the countdown turns error', (
    tester,
  ) async {
    final app = await _watch(tester);

    // ScareCountdown.imminentWithin: 10 s left is not yet imminent.
    await _tickTo(tester, app, seconds(20));
    expect(find.text(PlaybackPhaseLabel.next.toUpperCase()), findsOneWidget);
    expect(_colorOf(tester, '00:10'), isNot(_scheme(tester).error));

    await _tickTo(tester, app, seconds(21));
    expect(
      find.text(PlaybackPhaseLabel.imminent.toUpperCase()),
      findsOneWidget,
    );
    expect(_colorOf(tester, '00:09'), _scheme(tester).error);
    expectNoSpoilers();
  });

  testWidgets('AC-26: past the last scare there is no card', (tester) async {
    final app = await _watch(tester);

    await _tickTo(tester, app, seconds(125));

    expect(find.text(PlaybackPhaseLabel.noMore.toUpperCase()), findsOneWidget);
    expect(find.text('0:02:05'), findsOneWidget);
    expect(find.byType(NextScareCard), findsNothing);
  });

  testWidgets('AC-27: the finished screen is unchanged, with no description', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickTo(tester, app, threeScareMovie.runtime!);

    expect(
      find.text(PlaybackPhaseLabel.finished.toUpperCase()),
      findsOneWidget,
    );
    expect(find.text(MovieTimerLayout.backToMoviesLabel), findsOneWidget);
    expect(find.byType(NextScareCard), findsNothing);
    expectNoSpoilers();
  });

  testWidgets('AC-28, AC-33: the card is one node with no description', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _watch(tester);

    expect(find.bySemanticsLabel('Next scare: minor'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Door slams')), findsNothing);
    semantics.dispose();
  });
}
