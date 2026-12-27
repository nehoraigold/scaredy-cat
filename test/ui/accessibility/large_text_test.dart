import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../expand_scare_list.dart';
import '../large_text_phone.dart';
import '../main_screen_harness.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('The Haunting', [seconds(5), seconds(65)]);

const _longDescription =
    'The lights flicker, a door slams somewhere down the hall, and a figure '
    'appears in the mirror behind the main character for a split second.';
const _longMovie = Movie(
  title: 'The Haunting of the Very Long Title at Hill House Manor',
  jumpScares: [
    JumpScare(
      time: Duration(minutes: 42),
      description: _longDescription,
      type: JumpScareType.major,
    ),
  ],
);

Future<AppHarness> _pumpApp(WidgetTester tester, List<Movie> movies) async {
  useLargeTextOnPhone(tester);
  final app = AppHarness(movies);
  await app.pump(tester);
  return app;
}

void main() {
  testWidgets('AC-21: the movie list fits at text scale 2.0', (tester) async {
    await _pumpApp(tester, [_movie, _longMovie]);

    expect(tester.takeException(), isNull);
    expect(find.text(_movie.title), findsOneWidget);
  });

  testWidgets(
    'AC-22 and #104 AC-22: the idle movie screen fits at text scale 2.0',
    (tester) async {
      final app = await _pumpApp(tester, [_movie]);

      await app.openMovie(tester, _movie.title);

      expect(tester.takeException(), isNull);
      expect(find.text('Watch Movie'), findsOneWidget);
      await expandScareList(tester);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('#78 E-7: the playing movie screen fits at text scale 2.0', (
    tester,
  ) async {
    final app = await _pumpApp(tester, [_movie]);
    await app.openMovie(tester, _movie.title);

    await watchMovie(tester);
    app.clock.tickAt(const Duration(hours: 1, minutes: 59, seconds: 59));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byTooltip(PlaybackControl.pauseLabel), findsOneWidget);
  });

  testWidgets('AC-23 and #52 AC-10: the About tab fits at text scale 2.0', (
    tester,
  ) async {
    await _pumpApp(tester, [_movie]);

    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('This app was created'), findsOneWidget);
  });

  testWidgets('E-6: a long title and an expanded long description fit', (
    tester,
  ) async {
    final app = await _pumpApp(tester, [_longMovie]);
    // At 2x the header and search field push the card below the fold.
    await tester.ensureVisible(find.text(_longMovie.title));
    await tester.pumpAndSettle();
    await app.openMovie(tester, _longMovie.title);
    await expandScareList(tester);

    final tile = find.text('0:42:00');
    await tester.scrollUntilVisible(
      tile,
      100,
      scrollable: movieScreenScrollable,
    );
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(_longDescription),
      100,
      scrollable: movieScreenScrollable,
    );

    expect(tester.takeException(), isNull);
    expect(find.text(_longDescription), findsOneWidget);
  });

  testWidgets('E-7: an empty movie list fits at text scale 2.0', (
    tester,
  ) async {
    await _pumpApp(tester, const []);

    expect(tester.takeException(), isNull);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });

  testWidgets('E-7: the load error view fits at text scale 2.0', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    final reader = FakeMovieReader.failing(const MovieServerFailure(503));

    await tester.pumpWidget(MainScreenHarness(reader));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('503'), findsOneWidget);
  });
}
