import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

JumpScare _scare(int second, JumpScareType type) => JumpScare(
  time: Duration(seconds: second),
  description: 'Scare at $second',
  type: type,
);

final _mixed = buildMovie(
  title: 'Mixed Film',
  jumpScares: [
    _scare(90, JumpScareType.minor),
    _scare(10, JumpScareType.major),
    _scare(50, JumpScareType.unknown),
    _scare(30, JumpScareType.minor),
  ],
);

const _heading = 'Jump scares';

/// Tall enough that every block and tile is built.
Future<void> _open(WidgetTester tester, Movie movie) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
}

Finder _inSummary(String text) =>
    find.descendant(of: find.byType(ScareSummary), matching: find.text(text));

int _countOf(JumpScareType type) =>
    _mixed.jumpScares.where((scare) => scare.type == type).length;

void main() {
  testWidgets('#104 AC-10: the summary matches the movie scare list', (
    tester,
  ) async {
    await _open(tester, _mixed);

    expect(_inSummary('${_mixed.jumpScares.length}'), findsOneWidget);
    expect(_inSummary('${_countOf(JumpScareType.major)}'), findsOneWidget);
    expect(_inSummary('${_countOf(JumpScareType.minor)}'), findsOneWidget);
    expect(find.byType(JumpScareTile), findsNWidgets(_mixed.jumpScares.length));
  });

  testWidgets('#104 AC-11, #307: no scares hides the summary, the list and '
      'Watch Movie', (tester) async {
    await _open(tester, movieWithScaresAt('Quiet Film', const []));

    expect(tester.takeException(), isNull);
    expect(find.byType(ScareSummary), findsNothing);
    expect(find.byType(JumpScareTile), findsNothing);
    expect(find.text(MovieScreen.watchLabel), findsNothing);
    expect(find.text(MovieScreen.watchHint), findsNothing);
  });

  testWidgets('#104 AC-12: Watch Movie is the primary action, with the hint', (
    tester,
  ) async {
    await _open(tester, _mixed);

    expect(
      find.widgetWithText(PrimaryActionButton, 'Watch Movie'),
      findsOneWidget,
    );
    expect(
      find.text('Tap when the movie itself begins, after trailers and ads.'),
      findsOneWidget,
    );
  });

  testWidgets('#104 AC-13: Watch swaps the idle blocks for the timer', (
    tester,
  ) async {
    await _open(tester, _mixed);

    await watchMovie(tester);

    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(find.byType(ScareSummary), findsNothing);
    expect(find.byType(PrimaryActionButton), findsNothing);
    expect(find.text(MovieScreen.watchHint), findsNothing);
    // #105 AC-25 hides the scare list while the timer runs.
    expect(find.byType(JumpScareTile), findsNothing);
  });

  testWidgets('#104 AC-14: the Jump scares heading sits above the tiles', (
    tester,
  ) async {
    await _open(tester, _mixed);

    final headingBottom = tester.getBottomLeft(find.text(_heading)).dy;
    final firstTileTop = tester.getTopLeft(find.byType(JumpScareTile).first).dy;
    expect(headingBottom, lessThan(firstTileTop));
    expect(find.bySemanticsLabel('Jump scares'), findsOneWidget);
  });

  testWidgets('#104 AC-15: tiles show in time order', (tester) async {
    await _open(tester, _mixed);

    final tops = [
      for (final time in ['0:00:10', '0:00:30', '0:00:50', '0:01:30'])
        tester.getTopLeft(find.text(time)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
  });

  testWidgets('#104 AC-23: Watch and the tiles are at least 48 by 48', (
    tester,
  ) async {
    await _open(tester, _mixed);

    for (final target in [
      find.byType(PrimaryActionButton),
      ...find
          .byType(JumpScareTile)
          .evaluate()
          .map((element) => find.byWidget(element.widget)),
    ]) {
      final size = tester.getSize(target);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });
}
