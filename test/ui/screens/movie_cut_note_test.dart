import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/full_movie.dart';
import '../../fakes/movie_builder.dart';
import '../../fakes/movie_payloads.dart';
import '../../fakes/scare_at.dart';
import 'full_movie_harness.dart';
import 'movie_page_harness.dart';

final _watch = find.text(MovieScreen.watchLabel);
final _hint = find.text(MovieScreen.watchHint);
final _noScares = find.byType(NoJumpScaresCard);

double _top(WidgetTester tester, Finder finder) => tester.getTopLeft(finder).dy;

double _bottom(WidgetTester tester, Finder finder) =>
    tester.getBottomLeft(finder).dy;

/// A movie with a rating and a genre, decoded from movie data with [fields].
Movie _decoded(Map<String, Object?> fields) => MovieApiV1.decode(
  MoviePayloads.encodeMovies([
    {
      'title': 'Alien',
      'certification': 'R',
      'genres': ['horror'],
      ...fields,
    },
  ]),
).single;

void main() {
  testWidgets('#407 AC-12: every detail shows as the page opens, with the cut '
      'between the hint and the scares', (tester) async {
    await openMoviePage(tester, buildFullMovie(), spoilerFree: false);

    expect(textsIn(tester, movieDetails), fullMovieLines);
    final note = find.text(scareTimesNote);
    expect(note, findsOneWidget);
    expect(_top(tester, note), greaterThan(_bottom(tester, _hint)));
    expect(_bottom(tester, note), lessThan(_top(tester, listHeader)));
  });

  for (final (name, fields) in [
    ('missing', <String, Object?>{}),
    ('null', {'cut': null}),
    ('empty', {'cut': ''}),
    ('blank', {'cut': '  '}),
  ]) {
    for (final (kind, scares) in [
      (
        'scares',
        [
          {'time': '0:00:05', 'type': 'major'},
        ],
      ),
      ('no scares', <Object?>[]),
    ]) {
      testWidgets('#407 AC-13: with $kind and a cut that is $name, the page '
          'claims no cut', (tester) async {
        final handle = tester.ensureSemantics();
        final movie = _decoded({...fields, 'jumpScares': scares});
        await openMoviePage(tester, movie, spoilerFree: false);

        expectNoCutMention();
        expect(textsIn(tester, movieDetails), ['Rated R', 'Horror']);
        handle.dispose();
      });
    }
  }

  for (final cut in ['extended', "Director's"]) {
    testWidgets('#407 AC-14: the cut "$cut" shows as sent', (tester) async {
      final movie = buildFullMovie(cut: cut);
      await openMoviePage(tester, movie, spoilerFree: false);

      expect(textsIn(tester, cutNote), ['Scare times match this cut: $cut']);
    });
  }

  testWidgets('#407 AC-15: a movie with none of the details has no extra '
      'line, note or gap', (tester) async {
    final movie = buildMovie(
      title: 'Alien',
      year: '1979',
      director: 'Ridley Scott',
      jumpScares: [scareAt(seconds(5))],
    );
    await openMoviePage(tester, movie, spoilerFree: false);

    expectNoCutMention();
    expect(textsIn(tester, movieDetails), ['1979', 'Directed by Ridley Scott']);
    final summary = find.byType(ScareSummary);
    final button = find.byType(PrimaryActionButton);
    final list = find.byType(ScareListCard);
    for (final (above, below, gap) in [
      (movieDetails, summary, AppSpacing.headerBottom),
      (summary, button, AppSpacing.stackGap),
      (button, _hint, AppSpacing.hintTop),
      (_hint, list, AppSpacing.headingTop),
    ]) {
      expect(_top(tester, below) - _bottom(tester, above), gap);
    }
  });

  testWidgets('#407 AC-16: with no scares the note says the cut was checked, '
      'under the card', (tester) async {
    final movie = buildFullMovie(jumpScares: const []);
    await openMoviePage(tester, movie, spoilerFree: false);

    final note = find.text(noJumpScaresNote);
    expect(note, findsOneWidget);
    expect(_top(tester, note) - _bottom(tester, _noScares), AppSpacing.hintTop);
    expect(find.textContaining('Scare times match'), findsNothing);
    expect(textsIn(tester, movieDetails), fullMovieLines);
  });

  testWidgets('#407 AC-20: tapping the note does nothing, and a double tap on '
      'Watch Movie still starts the timer once', (tester) async {
    final app = await openMoviePage(
      tester,
      buildFullMovie(),
      spoilerFree: false,
    );

    await tester.tap(cutNote);
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(find.byType(MovieTimerLayout), findsNothing);

    await tester.tap(_watch);
    await tester.tap(_watch, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(MovieTimerLayout), findsOneWidget);
    expect(app.tapFeedback.tapCount, 1);
  });
}
