import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/scare_at.dart';
import '../large_text_phone.dart';
import 'movies_screen_harness.dart';

final _hairlines = find.byWidgetPredicate(
  (widget) => widget is ColoredBox && widget.color == AppSurfaceColors.hairline,
  description: 'hairline',
);

List<Movie> _movies(int count) => [
  for (var i = 1; i <= count; i++)
    Movie(
      id: 'test-movie-$i',
      title: 'Movie $i',
      year: '2000',
      jumpScares: const [],
    ),
];

Rect _rowRect(WidgetTester tester, int index) =>
    tester.getRect(find.byType(MovieRow).at(index));

void main() {
  testWidgets('AC-2: one DividedCard holds every row, with N−1 hairlines '
      'from rowStart to the right edge', (tester) async {
    await pumpMoviesScreen(tester, _movies(4));

    expect(find.byType(DividedCard), findsOneWidget);
    expect(find.byType(AppCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DividedCard),
        matching: find.byType(MovieRow),
      ),
      findsNWidgets(4),
    );
    final card = tester.getRect(find.byType(AppCard));
    expect(_hairlines, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      final rect = tester.getRect(_hairlines.at(i));
      expect(rect.left, card.left + AppSpacing.rowStart);
      expect(rect.right, card.right);
      expect(rect.height, 1);
    }
  });

  testWidgets('AC-3: the first row is 70 dp and each later row adds its '
      '1 dp line, so rows sit 71 dp apart', (tester) async {
    await pumpMoviesScreen(tester, _movies(3));

    expect(_rowRect(tester, 0).height, 70);
    expect(_rowRect(tester, 1).height, 70);
    expect(_rowRect(tester, 1).top - _rowRect(tester, 0).top, 71);
    expect(_rowRect(tester, 2).top - _rowRect(tester, 1).top, 71);
    expect(
      tester.getSize(find.byType(DividedCard)).height,
      3 * 70 + 2,
      reason: 'the lines add to the card, never taken from a row',
    );
  });

  testWidgets('AC-16: one movie shows one row and no divider; none shows '
      'the empty state', (tester) async {
    await pumpMoviesScreen(tester, _movies(1));
    expect(find.byType(MovieRow), findsOneWidget);
    expect(_hairlines, findsNothing);

    await pumpMoviesScreen(tester, const []);
    expect(find.byType(DividedCard), findsNothing);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });

  testWidgets('AC-17: the detail keeps the scare count copy', (tester) async {
    await pumpMoviesScreen(tester, [
      movieWithScaresAt('One', [seconds(1)]),
      const Movie(id: 'test-none', title: 'None', year: '1999', jumpScares: []),
    ]);

    expect(find.text('1 jump scare'), findsOneWidget);
    expect(find.text('1999 · 0 jump scares'), findsOneWidget);
  });

  testWidgets('AC-18: at large text the rows grow from 70 dp with nothing '
      'clipped', (tester) async {
    useLargeTextOnPhone(tester);
    await pumpMoviesScreen(tester, _movies(2));

    expect(tester.takeException(), isNull);
    expect(_rowRect(tester, 0).height, greaterThan(70));
    final title = tester.getRect(find.text('Movie 1').first);
    final detail = tester.getRect(find.text('2000 · 0 jump scares').first);
    expect(_rowRect(tester, 0).top, lessThanOrEqualTo(title.top));
    expect(_rowRect(tester, 0).bottom, greaterThanOrEqualTo(detail.bottom));
  });

  testWidgets('AC-18: at 320 dp wide nothing overflows', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMoviesScreen(tester, [
      Movie(
        id: 'test-long-title',
        title: List.filled(12, 'Longtitle').join(' '),
        year: '2000',
        jumpScares: const [],
      ),
    ]);

    expect(tester.takeException(), isNull);
  });
}
