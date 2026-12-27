import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../expand_scare_list.dart';
import '../material_app_harness.dart';
import '../watch_movie.dart';

const _watchMovie = 'Watch Movie';
const _at5s = '0:00:05';
const _at65s = '0:01:05';

final _outOfOrder = movieWithScaresAt('Out of Order', [
  seconds(65),
  seconds(5),
]);

Future<AppHarness> _open(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  return app;
}

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('AC-11: shows the movie title', (tester) async {
    await _open(tester, _outOfOrder);

    expect(find.text(_outOfOrder.title), findsOneWidget);
  });

  testWidgets('AC-12: lists scares top to bottom in time order', (
    tester,
  ) async {
    await _open(tester, _outOfOrder);
    await expandScareList(tester);

    expect(_top(tester, _at5s), lessThan(_top(tester, _at65s)));
  });

  testWidgets('AC-13: scares already in order are each shown once', (
    tester,
  ) async {
    await _open(
      tester,
      movieWithScaresAt('In Order', [seconds(5), seconds(65)]),
    );
    await expandScareList(tester);

    expect(find.text(_at5s), findsOneWidget);
    expect(find.text(_at65s), findsOneWidget);
  });

  testWidgets('AC-13: scares at the same time are both shown', (tester) async {
    await _open(tester, movieWithScaresAt('Twins', [seconds(5), seconds(5)]));
    await expandScareList(tester);

    expect(find.text(_at5s), findsNWidgets(2));
  });

  testWidgets(
    'AC-14: before starting, Watch Movie shows and playback does not',
    (tester) async {
      await _open(tester, _outOfOrder);

      expect(find.text(_watchMovie), findsOneWidget);
      expect(find.byType(ScareCountdownHero), findsNothing);
      expect(find.text('0:00:00'), findsNothing);
    },
  );

  // AC-35 in playback_flow_test.dart covers the toggle; this adds that the
  // Watch Movie button goes away.
  testWidgets('AC-15: Watch Movie is replaced by the countdown timer', (
    tester,
  ) async {
    await _open(tester, _outOfOrder);

    await watchMovie(tester);

    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(find.text(_watchMovie), findsNothing);
  });

  testWidgets('AC-16: every tile starts collapsed', (tester) async {
    await _open(tester, _outOfOrder);

    for (final scare in _outOfOrder.jumpScares) {
      expect(find.text(scare.description), findsNothing);
    }
  });

  testWidgets('E-1: a movie with no scares can still be watched', (
    tester,
  ) async {
    final quiet = movieWithScaresAt('Quiet Film', const []);
    await _open(tester, quiet);
    expect(find.text(quiet.title), findsOneWidget);

    await watchMovie(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(ScareCountdownHero), findsOneWidget);
  });

  testWidgets(
    'E-4 and #110 E-6: double-tapping Watch Movie opens one Ready screen',
    (tester) async {
      final app = await _open(tester, _outOfOrder);

      await tester.tap(find.text(_watchMovie));
      await tester.tap(find.text(_watchMovie));
      await tester.pumpAndSettle();
      expect(find.byType(ReadyScreen), findsOneWidget);
      await tester.tap(find.text(ReadyScreen.startLabel));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ReadyScreen), findsNothing);
      expect(find.byType(ScareCountdownHero), findsOneWidget);
      expect(app.createdClocks, hasLength(1));
      expect(app.clock.isRunning, isTrue);
    },
  );

  testWidgets('AC-9: MovieScreen', (tester) async {
    await expectRendersCleanly(
      tester,
      const MovieScreen(testMovie),
      find.text('Watch Movie'),
    );
  });
}
