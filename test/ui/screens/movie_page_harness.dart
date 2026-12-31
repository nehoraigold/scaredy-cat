import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/general_harness.dart';

/// One scare of each type, out of order. Nothing else on its page has a
/// digit, so any digit there is a count or a time.
final mixedMovie = buildMovie(
  title: 'Mixed Film',
  jumpScares: const [
    JumpScare(
      time: Duration(minutes: 14, seconds: 29),
      description: 'Door slams',
      type: JumpScareType.minor,
    ),
    JumpScare(
      time: Duration(seconds: 30),
      description: 'Ghost in mirror',
      type: JumpScareType.major,
    ),
    JumpScare(
      time: Duration(hours: 1, minutes: 23, seconds: 20),
      description: 'Something moves',
      type: JumpScareType.unknown,
    ),
  ],
);

/// [mixedMovie]'s rows in movie order, with and without their times.
const mixedRowsWithTimes = [
  ['Major', '0:00:30'],
  ['Minor', '0:14:29'],
  ['Unknown', '1:23:20'],
];
const mixedRowsWithoutTimes = [
  ['Major'],
  ['Minor'],
  ['Unknown'],
];

/// A movie with [count] scares a minute apart, going round every type.
Movie movieWithScareCount(int count) => buildMovie(
  title: 'Long Film',
  jumpScares: [
    for (var index = 0; index < count; index++)
      scareOfTypeAt(
        Duration(minutes: index + 1),
        JumpScareType.values[index % JumpScareType.values.length],
      ),
  ],
);

final digits = RegExp(r'\d');

/// Checks that screen readers hear no digit anywhere on the page.
void expectNoDigitsHeard() {
  expect(find.semantics.byLabel(digits), findsNothing);
  expect(find.semantics.byValue(digits), findsNothing);
}

final scareRows = find.byType(JumpScareTile);

final listHeader = find.descendant(
  of: find.byType(ScareListCard),
  matching: find.text(ScareListCard.heading),
);

/// Pumps the app with Spoiler-free saved as [spoilerFree] and opens
/// [movie]'s page.
Future<AppHarness> openMoviePage(
  WidgetTester tester,
  Movie movie, {
  required bool spoilerFree,
}) async {
  final app = AppHarness([movie]);
  await storeSpoilerFree(app, value: spoilerFree);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  return app;
}

/// Taps the "Jump scares" row and settles.
Future<void> tapListHeader(WidgetTester tester) async {
  await tester.tap(listHeader);
  await tester.pumpAndSettle();
}

/// The texts inside [finder], top to bottom.
List<String?> textsIn(WidgetTester tester, Finder finder) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: finder, matching: find.byType(Text)),
  ))
    text.data,
];

/// The texts of each scare row that is built, in order.
List<List<String?>> rowTexts(WidgetTester tester) => [
  for (final tile in tester.widgetList(scareRows).toList())
    textsIn(tester, find.byWidget(tile)),
];

/// Checks that the built scare rows show exactly [rows], in order, and that
/// screen readers hear each row's texts in the order shown.
void expectRowsShownAndRead(WidgetTester tester, List<List<String>> rows) {
  expect(rowTexts(tester), rows);
  for (final row in rows) {
    expect(find.semantics.byLabel(row.join(', ')), findsOne);
  }
}

/// Checks the page as it opens with spoiler-free on: the level instead of
/// counts, and a closed list. Offstage widgets count, so a page still in
/// its transition is checked too.
void expectSpoilerFreeLook() {
  expect(find.byType(ScareLevelCard, skipOffstage: false), findsOneWidget);
  expect(find.byType(ScareSummary, skipOffstage: false), findsNothing);
  expect(find.byType(JumpScareTile, skipOffstage: false), findsNothing);
}

/// Checks the page as it opens with spoiler-free off: the counts instead of
/// a level, and an open list.
void expectFullLook() {
  expect(find.byType(ScareLevelCard, skipOffstage: false), findsNothing);
  expect(find.byType(ScareSummary, skipOffstage: false), findsOneWidget);
  expect(find.byType(JumpScareTile, skipOffstage: false), findsWidgets);
}
