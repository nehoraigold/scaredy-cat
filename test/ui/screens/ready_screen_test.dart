import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../find_back_button.dart';
import 'ready_screen_harness.dart';

Finder _onReady(Finder matching) =>
    find.descendant(of: find.byType(ReadyScreen), matching: matching);

void main() {
  testWidgets('AC-1: Watch Movie opens the Ready screen without starting', (
    tester,
  ) async {
    final app = await openReady(tester);

    expect(find.byType(ReadyScreen), findsOneWidget);
    expect(playbackOf(tester).hasStarted, isFalse);
    expect(app.clock.isRunning, isFalse);
  });

  testWidgets('AC-2: the Ready screen shows the movie title', (tester) async {
    await openReady(tester);

    expect(_onReady(find.text(readyMovie.title)), findsOneWidget);
  });

  testWidgets('AC-3: the Ready screen shows the instruction', (tester) async {
    await openReady(tester);

    expect(
      find.text(
        'Press Start when the movie itself begins, after the trailers and ads.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC-4: Test vibration vibrates the phone once', (tester) async {
    final app = await openReady(tester);

    await tapAndSettle(tester, testButton);

    expect(app.hapticDevice.vibrations, 1);
    expectCardShows(HapticStatusMessage.sent);
  });

  testWidgets('AC-6: an unavailable device says so before any test', (
    tester,
  ) async {
    final app = await openReady(tester, isUnavailable: true);

    expectCardShows(HapticStatusMessage.unavailable);
    expect(HapticStatusMessage.unavailable.glyph, AppGlyph.scareWarning);
    expect(app.hapticDevice.vibrations, 0);
  });

  testWidgets("AC-7: I didn't shows the not-felt warning in words", (
    tester,
  ) async {
    await openReady(tester);
    await tapAndSettle(tester, testButton);

    await tapAndSettle(tester, find.text(HapticStatusCard.notFeltLabel));

    expectCardShows(HapticStatusMessage.notFelt);
    expect(HapticStatusMessage.notFelt.glyph, AppGlyph.scareWarning);
  });

  testWidgets('AC-8: Start runs the timer and returns to the Movie screen', (
    tester,
  ) async {
    final app = await openReady(tester);

    await tapAndSettle(tester, startButton);

    expect(find.byType(ReadyScreen), findsNothing);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  final backs = <String, Future<void> Function(WidgetTester)>{
    'system Back': (tester) => tester.binding.handlePopRoute(),
    'the on-screen button': (tester) => tester.tap(screenBackButton),
  };
  for (final MapEntry(key: name, value: goBack) in backs.entries) {
    testWidgets('AC-9: $name returns to the Movie screen, not started', (
      tester,
    ) async {
      final app = await openReady(tester);

      await goBack(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ReadyScreen), findsNothing);
      expect(find.text(MovieScreen.watchLabel), findsOneWidget);
      expect(playbackOf(tester).hasStarted, isFalse);
      expect(app.hapticDevice.vibrations, 0);
    });
  }

  testWidgets('AC-10: the Ready screen shows no scare times or descriptions', (
    tester,
  ) async {
    await openReady(tester);
    final scare = readyMovie.jumpScares.single;

    expect(_onReady(find.text(scare.description)), findsNothing);
    expect(_onReady(find.text('0:00:05')), findsNothing);
    expect(_onReady(find.textContaining('Jump scares')), findsNothing);
    expect(const ReadyScreen(readyMovie).movie, same(readyMovie));
  });
}
