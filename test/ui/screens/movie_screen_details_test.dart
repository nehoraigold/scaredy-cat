import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/movie_details.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/components/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../app_harness.dart';
import '../watch_movie.dart';
import 'movie_timer_harness.dart';

const _runtime = Duration(hours: 1, minutes: 52);

const _detailed = Movie(
  id: 'test-the-haunting',
  title: 'The Haunting',
  year: '1963',
  runtime: _runtime,
  director: 'Robert Wise',
  jumpScares: [
    JumpScare(
      time: Duration(minutes: 10),
      description: 'A door slams',
      type: JumpScareType.major,
    ),
  ],
);

final _details = find.byType(MovieDetails);

Future<void> _open(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
}

Iterable<String> _textsIn(WidgetTester tester, Finder finder) => tester
    .widgetList<Text>(find.descendant(of: finder, matching: find.byType(Text)))
    .map((text) => text.data!);

void main() {
  testWidgets('AC-19: details sit below the title, above summary and Watch', (
    tester,
  ) async {
    await _open(tester, _detailed);

    expect(find.text('1963 · 1 h 52 min'), findsOneWidget);
    expect(find.text('Directed by Robert Wise'), findsOneWidget);
    final top = tester.getTopLeft(_details).dy;
    final bottom = tester.getBottomLeft(_details).dy;
    expect(tester.getBottomLeft(find.text(_detailed.title)).dy, lessThan(top));
    expect(bottom, lessThan(tester.getTopLeft(find.byType(ScareSummary)).dy));
    expect(
      bottom,
      lessThan(tester.getTopLeft(find.text(MovieScreen.watchLabel)).dy),
    );
  });

  testWidgets('AC-20: a movie with no details has no MovieDetails', (
    tester,
  ) async {
    await _open(
      tester,
      const Movie(id: 'test-plain', title: 'Plain', jumpScares: []),
    );

    expect(_details, findsNothing);
  });

  testWidgets('AC-21: some details show with no placeholder text', (
    tester,
  ) async {
    await _open(
      tester,
      const Movie(
        id: 'test-partial',
        title: 'Partial',
        year: '1963',
        jumpScares: [],
      ),
    );

    expect(_textsIn(tester, _details), ['1963']);
    for (final placeholder in ['Unknown', 'N/A', 'Directed by']) {
      expect(find.textContaining(placeholder), findsNothing);
    }
  });

  testWidgets('AC-22: Ready has no details', (tester) async {
    await _open(tester, _detailed);
    await openReadyScreen(tester);

    expect(find.byType(ReadyScreen), findsOneWidget);
    expect(_details, findsNothing);
  });

  testWidgets('AC-22: playing and paused have no details', (tester) async {
    await startTimer(tester, _detailed, elapsed: const Duration(minutes: 1));
    expect(_details, findsNothing);

    await tester.tap(find.byType(PlaybackControl));
    await tester.pumpAndSettle();
    expect(_details, findsNothing);
  });

  testWidgets('AC-22: finished has no details', (tester) async {
    await startTimer(tester, _detailed, elapsed: _runtime);

    expect(_details, findsNothing);
  });

  testWidgets('AC-23: the details never mention scares', (tester) async {
    await _open(tester, _detailed);

    for (final text in _textsIn(tester, _details)) {
      expect(text.toLowerCase(), isNot(contains('scare')));
      expect(text, isNot(contains('0:10:00')));
    }
  });

  testWidgets('AC-27: a 30 second runtime is left out without error', (
    tester,
  ) async {
    await _open(
      tester,
      const Movie(
        id: 'test-short',
        title: 'Short',
        year: '1963',
        runtime: Duration(seconds: 30),
        jumpScares: [],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(_textsIn(tester, _details), ['1963']);
  });

  testWidgets('AC-28: Watch Movie still opens Ready', (tester) async {
    await _open(tester, _detailed);
    await openReadyScreen(tester);

    expect(find.byType(ReadyScreen), findsOneWidget);
  });
}
