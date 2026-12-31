import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../find_glyph.dart';
import '../material_app_harness.dart';
import 'component_harness.dart';

final _threeScares = [for (var i = 1; i <= 3; i++) scareAt(seconds(i))];
final _withYear = buildMovie(
  title: 'Alien',
  year: '1999',
  jumpScares: _threeScares,
);
final _noYear = buildMovie(title: 'Alien', jumpScares: _threeScares);
final _oneScare = movieWithScaresAt('Alien', [seconds(1)]);
final _noScares = buildMovie(title: 'Alien');
const _subtitle = '1999 · 3 jump scares';
final _longTitle = buildMovie(
  title: List.filled(16, 'Title').join(' '),
  year: '1999',
  jumpScares: _threeScares,
);

Future<void> _pumpCard(WidgetTester tester, Movie movie) => pumpComponent(
  tester,
  MovieRow(movie: movie, showsScareCount: true, onTap: () {}),
);

void main() {
  testWidgets('AC-5: with no providers in scope, a tap calls onTap once', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      MovieRow(movie: _noScares, showsScareCount: true, onTap: () => taps++),
    );

    await tester.tap(find.byType(MovieRow));

    expect(taps, 1);
  });

  testWidgets('AC-8: the subtitle shows the year and the count', (
    tester,
  ) async {
    await _pumpCard(tester, _withYear);

    expect(find.text(_subtitle), findsOneWidget);
  });

  testWidgets('AC-9: with no year, the subtitle is only the count', (
    tester,
  ) async {
    await _pumpCard(tester, _noYear);

    expect(find.text('3 jump scares'), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('AC-10: one scare is singular, and zero scares still opens', (
    tester,
  ) async {
    await _pumpCard(tester, _oneScare);
    expect(find.text('1 jump scare'), findsOneWidget);

    var taps = 0;
    await pumpComponent(
      tester,
      MovieRow(movie: _noScares, showsScareCount: true, onTap: () => taps++),
    );
    expect(find.text('No jump scares'), findsOneWidget);
    await tester.tap(find.byType(MovieRow));
    expect(taps, 1);
  });

  testWidgets('AC-11: one tappable button node with a spoken label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpCard(tester, _withYear);
    expect(
      tester.getSemantics(find.byType(MovieRow)),
      matchesSemantics(
        label: 'Alien, 1999, 3 jump scares',
        isButton: true,
        hasTapAction: true,
      ),
    );

    await _pumpCard(tester, _noYear);
    expect(
      tester.getSemantics(find.byType(MovieRow)),
      matchesSemantics(
        label: 'Alien, 3 jump scares',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('AC-12: an 80-character title wraps and keeps the chevron', (
    tester,
  ) async {
    await _pumpCard(tester, _longTitle);

    expect(_longTitle.title.length, greaterThanOrEqualTo(80));
    expect(tester.takeException(), isNull);
    final titleHeight = tester.getSize(find.text(_longTitle.title)).height;
    final subtitleHeight = tester.getSize(find.text(_subtitle)).height;
    // One title line is under 1.5 subtitle lines, so more means it wrapped.
    expect(titleHeight, greaterThan(subtitleHeight * 1.5));
    final chevron = tester.getRect(findGlyph(AppGlyph.rowChevron));
    expect(chevron.right, lessThanOrEqualTo(phoneWidth));
  });

  testWidgets('AC-9: MovieRow', (tester) async {
    await expectRendersCleanly(
      tester,
      MovieRow(movie: testMovie, showsScareCount: true, onTap: () {}),
      find.text(testMovie.title),
    );
  });
}
