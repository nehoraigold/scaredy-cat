import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../large_text_phone.dart';

final _quiet = movieWithScaresAt('Quiet Film', const []);
final _scary = movieWithScaresAt('Scary', [seconds(10)]);

final _card = find.byType(NoJumpScaresCard);

T _read<T>(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<T>();

void _expectNothingStarted(WidgetTester tester, AppHarness app) {
  expect(find.byType(ReadyScreen), findsNothing);
  expect(find.byType(MovieScreen), findsOneWidget);
  expect(_read<MovieSelection>(tester).value, isNull);
  expect(_read<PlaybackController>(tester).isPlaying, isFalse);
  expect(app.clock.isRunning, isFalse);
}

Future<AppHarness> _open(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  return app;
}

void main() {
  testWidgets('E-4: tapping the card, and below it where Watch Movie was, '
      'starts nothing', (tester) async {
    final app = await _open(tester, _quiet);

    await tester.tap(_card);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getBottomLeft(_card) + const Offset(100, 40));
    await tester.pumpAndSettle();

    _expectNothingStarted(tester, app);
  });

  testWidgets('E-5: rapid taps on the card, then Back, leave the list '
      'intact', (tester) async {
    final app = await _open(tester, _quiet);

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(_card);
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    await app.systemBack(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsNothing);
    expect(find.widgetWithText(MovieRow, _quiet.title), findsOneWidget);
  });

  testWidgets('E-6: on a 360x640 phone at 2x text nothing overflows, and the '
      'card is reachable by scrolling', (tester) async {
    useLargeTextOnPhone(tester);
    await _open(tester, _quiet);

    await tester.scrollUntilVisible(
      find.text(NoJumpScaresCard.message.text),
      100,
      scrollable: find
          .descendant(
            of: find.byType(MovieScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(tester.takeException(), isNull);
    expect(_card, findsOneWidget);
  });

  testWidgets('E-8: a movie with scares never shows the card, in any frame '
      'of opening it', (tester) async {
    final app = AppHarness([_scary]);
    await app.pump(tester);

    await tester.tap(find.widgetWithText(MovieRow, _scary.title));
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(_card, findsNothing);
    }
    await tester.pumpAndSettle();
    expect(_card, findsNothing);
    expect(find.text(MovieScreen.watchLabel), findsOneWidget);
  });
}
