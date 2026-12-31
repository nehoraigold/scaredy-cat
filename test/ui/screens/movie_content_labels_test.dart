import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/movie_payloads.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../watch_movie.dart';
import 'content_labels_harness.dart';
import 'movie_page_harness.dart';

const _gore = 'gore';

/// Anything seen or heard that names the label, or says what a movie has.
final _anyMention = RegExp('gore|contains', caseSensitive: false);

final _details = find.byType(MovieDetails);
final _noScares = find.byType(NoJumpScaresCard);

double _top(WidgetTester tester, Finder finder) => tester.getTopLeft(finder).dy;

double _bottom(WidgetTester tester, Finder finder) =>
    tester.getBottomLeft(finder).dy;

void _expectNoLabels() {
  expect(labelTags, findsNothing);
  expect(find.textContaining(_anyMention), findsNothing);
  expect(find.bySemanticsLabel(_anyMention), findsNothing);
}

Movie _decoded(Map<String, Object?> fields) => MovieApiV1.decode(
  MoviePayloads.encodeMovies([
    {'title': 'Plain Film', 'year': '1963', ...fields},
  ]),
).single;

void main() {
  for (final (spoilerFree, summary) in [
    (false, find.byType(ScareSummary)),
    (true, find.byType(ScareLevelCard)),
  ]) {
    testWidgets('#394 AC-7, AC-8: with spoiler-free $spoilerFree the tag shows '
        'between the details and what follows', (tester) async {
      await openMoviePage(tester, goreMovie(), spoilerFree: spoilerFree);

      expect(tagOf(_gore), findsOneWidget);
      expect(textsIn(tester, labelTags), [_gore]);
      expect(_top(tester, labelTags), greaterThan(_bottom(tester, _details)));
      expect(_bottom(tester, labelTags), lessThan(_top(tester, summary)));
      expect(
        _bottom(tester, labelTags),
        lessThan(_top(tester, find.text(MovieScreen.watchLabel))),
      );
    });

    testWidgets('#394 AC-9: with spoiler-free $spoilerFree a movie with no '
        'scares shows the tag, then the card', (tester) async {
      final movie = goreMovie(jumpScares: const []);
      await openMoviePage(tester, movie, spoilerFree: spoilerFree);

      expect(tagOf(_gore), findsOneWidget);
      expect(_bottom(tester, labelTags), lessThan(_top(tester, _noScares)));
    });

    for (final (name, fields) in [
      ('no labels', <String, Object?>{}),
      (
        'only unknown labels',
        {
          'contentLabels': ['body_horror'],
        },
      ),
    ]) {
      testWidgets('#394 AC-11: with spoiler-free $spoilerFree a movie with '
          '$name shows and says nothing', (tester) async {
        final handle = tester.ensureSemantics();
        final scary = _decoded({
          ...fields,
          'jumpScares': [
            {'time': '0:00:05'},
          ],
        });
        await openMoviePage(tester, scary, spoilerFree: spoilerFree);

        _expectNoLabels();
        final gap = _top(tester, summary) - _bottom(tester, _details);
        expect(gap, AppSpacing.headerBottom);
        handle.dispose();
      });

      testWidgets('#394 AC-11: with spoiler-free $spoilerFree a movie with '
          '$name and no scares shows and says nothing', (tester) async {
        final handle = tester.ensureSemantics();
        await openMoviePage(tester, _decoded(fields), spoilerFree: spoilerFree);

        _expectNoLabels();
        final gap = _top(tester, _noScares) - _bottom(tester, _details);
        expect(gap, AppSpacing.headerBottom);
        handle.dispose();
      });
    }
  }

  testWidgets('#394 AC-10: with no details the tag sits under the title, in '
      'line with it', (tester) async {
    final movie = buildMovie(
      title: 'Red Film',
      contentLabels: {ContentLabel.gore},
    );
    await openMoviePage(tester, movie, spoilerFree: false);

    final title = find.text(movie.title);
    expect(_details, findsNothing);
    expect(_top(tester, tagOf(_gore)), greaterThan(_bottom(tester, title)));
    expect(tester.getTopLeft(tagOf(_gore)).dx, tester.getTopLeft(title).dx);
  });

  for (final labeledFirst in [true, false]) {
    testWidgets('#394 AC-12: only the labeled movie shows the tag, opened '
        '${labeledFirst ? 'first' : 'second'}', (tester) async {
      final labeled = goreMovie();
      final plain = movieWithScaresAt('Plain Film', [seconds(5)]);
      final app = AppHarness([labeled, plain]);
      await app.pump(tester);

      for (final movie in labeledFirst ? [labeled, plain] : [plain, labeled]) {
        await app.openMovie(tester, movie.title);
        expect(
          tagOf(_gore),
          movie == labeled ? findsOneWidget : findsNothing,
          reason: movie.title,
        );
        await app.systemBack(tester);
      }
    });
  }

  testWidgets('#394 AC-13: the tag shows while another movie plays', (
    tester,
  ) async {
    final labeled = goreMovie();
    final app = AppHarness([nowPlayingMovie, labeled]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);
    await app.systemBack(tester);

    await app.openMovie(tester, labeled.title);

    expect(tagOf(_gore), findsOneWidget);
    expect(nowPlayingBar, findsOneWidget);
  });
}
