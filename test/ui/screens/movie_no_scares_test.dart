import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';

final _noScares = buildMovie(
  title: 'The Blair Witch Project',
  year: '1999',
  runtime: const Duration(minutes: 81),
  director: 'Daniel Myrick & Eduardo Sánchez',
);
final _withScares = movieWithScaresAt('Scary', [seconds(10), seconds(20)]);

final _card = find.byType(NoJumpScaresCard);
final _message = find.text(NoJumpScaresCard.message.text);

Future<AppHarness> _open(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  return app;
}

void main() {
  testWidgets('AC-1: no Watch Movie and no hint for a movie with no '
      'scares', (tester) async {
    await _open(tester, _noScares);

    expect(find.text(MovieScreen.watchLabel), findsNothing);
    expect(find.text(MovieScreen.watchHint), findsNothing);
    expect(find.byType(PrimaryActionButton), findsNothing);
  });

  testWidgets('AC-2: the message shows, in one status card with no '
      'action', (tester) async {
    await _open(tester, _noScares);

    expect(_message, findsOneWidget);
    expect(find.byType(StatusCard), findsOneWidget);
    expect(tester.widget<StatusCard>(find.byType(StatusCard)).action, isNull);
    expect(find.descendant(of: _card, matching: _message), findsOneWidget);
  });

  testWidgets('AC-3: a movie with scares keeps Watch Movie, the hint, the '
      'stats, the heading and the list, and has no card', (tester) async {
    await _open(tester, _withScares);

    expect(find.text(MovieScreen.watchLabel), findsOneWidget);
    expect(find.text(MovieScreen.watchHint), findsOneWidget);
    expect(find.byType(ScareSummary), findsOneWidget);
    expect(find.byType(SectionHeading), findsOneWidget);
    expect(find.byType(DividedCard), findsWidgets);
    expect(_card, findsNothing);
  });

  // No spoiler-free setting exists in the app yet, so this checks the
  // property that makes it safe either way: the card carries no count, time
  // or type, only the fixed sentence.
  testWidgets('AC-4: the card shows only its fixed sentence, which spoils '
      'nothing', (tester) async {
    await _open(tester, _noScares);
    final texts = [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: _card, matching: find.byType(Text)),
      ))
        text.data,
    ];

    expect(texts, [NoJumpScaresCard.message.text]);
    expect(texts.single, isNot(matches(RegExp(r'\d|major|minor'))));
  });

  testWidgets('E-1: with no year, runtime or director the card sits under '
      'the title', (tester) async {
    await _open(tester, buildMovie(title: 'Bare'));

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieDetails), findsNothing);
    expect(
      tester.getTopLeft(_card).dy -
          tester.getBottomLeft(find.byType(ScreenHeader)).dy,
      22,
    );
  });

  testWidgets('E-3: an empty list shows the card, one scare at 0 shows '
      'Watch Movie', (tester) async {
    final empty = movieWithScaresAt('Empty', const []);
    final atZero = movieWithScaresAt('At zero', [seconds(0)]);
    final app = AppHarness([empty, atZero]);
    await app.pump(tester);

    await app.openMovie(tester, empty.title);
    expect(_card, findsOneWidget);
    await app.systemBack(tester);

    await app.openMovie(tester, atZero.title);
    expect(_card, findsNothing);
    expect(find.text(MovieScreen.watchLabel), findsOneWidget);
  });
}
