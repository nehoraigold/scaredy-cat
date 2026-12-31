import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/cards/card_hairline.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/movie_payloads.dart';
import 'full_movie_harness.dart' show cutNote;
import 'movie_page_harness.dart';
import 'movie_summary_harness.dart';

final _watch = find.byType(PrimaryActionButton);
final _hint = find.text(MovieScreen.watchHint);
final _scareList = find.byType(ScareListCard);
final _noScares = find.byType(NoJumpScaresCard);

/// A movie decoded from data with a blank description.
Movie _blankDescription({required bool hasScares}) => MovieApiV1.decode(
  MoviePayloads.encodeMovies([
    {
      'title': 'Blank Film',
      'description': ' \n ',
      'jumpScares': [
        if (hasScares) {'time': '0:00:05', 'type': 'major'},
      ],
    },
  ]),
).single;

/// Checks that each of [blocks] starts its gap below the one before it.
void _expectStacked(WidgetTester tester, List<(double, Finder)> blocks) {
  for (var index = 1; index < blocks.length; index++) {
    final (gap, block) = blocks[index];
    final above = blocks[index - 1].$2;
    expect(
      topOf(tester, block) - bottomOf(tester, above),
      gap,
      reason: '$block',
    );
  }
}

void main() {
  for (final spoilerFree in [false, true]) {
    final mode = spoilerFree ? 'on' : 'off';
    final ac = spoilerFree ? 'AC-7' : 'AC-6';

    testWidgets('#365 $ac: with spoiler-free $mode, Summary starts closed and '
        'only the scare list follows the setting', (tester) async {
      final handle = tester.ensureSemantics();
      await openMoviePage(tester, describedMovie(), spoilerFree: spoilerFree);

      expect(summaryHeader, findsOneWidget);
      expect(find.text(premise), findsNothing);
      expect(find.semantics.byLabel(premise), findsNothing);
      expect(scareRows, spoilerFree ? findsNothing : findsWidgets);
      handle.dispose();
    });

    testWidgets('#365 AC-8: with spoiler-free $mode, a tap shows the text as '
        'sent and a second tap hides it', (tester) async {
      await openMoviePage(tester, describedMovie(), spoilerFree: spoilerFree);

      await tapSummary(tester);
      final text = tester.widget<Text>(summaryText);
      final scheme = Theme.of(tester.element(summaryText)).colorScheme;
      expect(text.data, premise);
      expect(text.textAlign, isNull);
      expect(
        text.style,
        AppContentTypography.movieDescription.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );

      await tapSummary(tester);
      expect(find.text(premise), findsNothing);
    });

    testWidgets('#365 AC-11: with spoiler-free $mode and no scares, Summary '
        'follows the no-scares card', (tester) async {
      final movie = describedMovie(jumpScares: const []);
      await openMoviePage(tester, movie, spoilerFree: spoilerFree);

      _expectStacked(tester, [
        (0, _noScares),
        (AppSpacing.stackGap, summaryCard),
      ]);
      expect(find.text(premise), findsNothing);
      await tapSummary(tester);
      expect(find.text(premise), findsOneWidget);
    });
  }

  testWidgets('#365 AC-8: the text sits under a hairline, inset like a row', (
    tester,
  ) async {
    await openMoviePage(tester, describedMovie(), spoilerFree: true);
    await tapSummary(tester);

    final line = tester.getRect(
      find.descendant(of: summaryCard, matching: find.byType(CardHairline)),
    );
    final card = tester.getRect(summaryCard);
    final box = tester.getRect(summaryBox);
    expect((line.left, line.right), (card.left, card.right));
    expect(box.left - card.left, AppSpacing.rowStart);
    expect(card.right - box.right, AppSpacing.rowStart);
    expect(box.top - line.bottom, AppSpacing.md);
    expect(card.bottom - box.bottom, AppSpacing.md);
    expect(tester.getTopLeft(summaryText), box.topLeft);
  });

  for (final hasScares in [true, false]) {
    for (final (name, movie) in [
      (
        'no',
        describedMovie(description: null, jumpScares: hasScares ? null : []),
      ),
      ('a blank', _blankDescription(hasScares: hasScares)),
    ]) {
      testWidgets('#365 AC-9: with $name description and '
          '${hasScares ? 'scares' : 'no scares'}, there is no Summary and no '
          'gap', (tester) async {
        await openMoviePage(tester, movie, spoilerFree: false);

        expect(summaryCard, findsNothing);
        expect(find.text('Summary'), findsNothing);
        if (hasScares) {
          _expectStacked(tester, [
            (0, _hint),
            (AppSpacing.headingTop, _scareList),
          ]);
        }
      });
    }
  }

  for (final cut in [null, 'Theatrical']) {
    testWidgets('#365 AC-10: with the cut $cut, Summary sits between Watch '
        'Movie and the scares, and never moves the button', (tester) async {
      final plain = describedMovie(description: null, cut: cut);
      final app = await openMoviePage(tester, plain, spoilerFree: false);
      final button = tester.getRect(_watch);
      await app.unmount(tester);

      await openMoviePage(tester, describedMovie(cut: cut), spoilerFree: false);
      _expectStacked(tester, [
        (0, _watch),
        (AppSpacing.hintTop, _hint),
        if (cut != null) (0, cutNote),
        (AppSpacing.headingTop, summaryCard),
        (AppSpacing.stackGap, _scareList),
      ]);
      expect(tester.getRect(_watch), button);

      await tapSummary(tester);
      expect(tester.getRect(_watch), button);
    });
  }

  testWidgets('#365 AC-11: with no scares and a known cut, Summary follows '
      'the cut note', (tester) async {
    final movie = describedMovie(jumpScares: const [], cut: 'Theatrical');
    await openMoviePage(tester, movie, spoilerFree: false);

    _expectStacked(tester, [
      (0, _noScares),
      (0, cutNote),
      (AppSpacing.stackGap, summaryCard),
    ]);
  });
}
