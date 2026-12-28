import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/notification_status_message.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../app_harness.dart';
import '../find_back_button.dart';
import '../watch_movie.dart';
import 'ready_screen_harness.dart';

final _turnOn = find.text(NotificationStatusMessage.turnOnLabel);
final _card = find.byType(NotificationStatusCard);

void _expectShows(StatusMessage message) =>
    expect(find.text(message.text), findsOneWidget);

Future<void> _visitReadyAgain(WidgetTester tester) async {
  await tapAndSettle(tester, screenBackButton);
  await tapAndSettle(tester, find.text(MovieScreen.watchLabel));
}

void main() {
  testWidgets('AC-23: not asked shows the copy and the button', (tester) async {
    final app = await openReady(
      tester,
      backgroundAccess: BackgroundWarningAccess.notRequested,
    );

    _expectShows(NotificationStatusMessage.notRequested);
    expect(_turnOn, findsOneWidget);
    expect(app.backgroundWarningPermission.requests, 0);
  });

  for (final result in [
    BackgroundWarningAccess.allowed,
    BackgroundWarningAccess.denied,
  ]) {
    testWidgets('AC-23: tapping the button asks once, then ${result.name}', (
      tester,
    ) async {
      final app = await openReady(
        tester,
        backgroundAccess: BackgroundWarningAccess.notRequested,
      );
      app.backgroundWarningPermission.accessAfterRequest = result;

      await tapAndSettle(tester, _turnOn);

      expect(app.backgroundWarningPermission.requests, 1);
      _expectShows(NotificationStatusMessage.of(result)!);
      expect(_turnOn, findsNothing);
    });
  }

  testWidgets('AC-25: unsupported shows no card', (tester) async {
    await openReady(tester);

    expect(_card, findsNothing);
  });

  testWidgets('AC-25: no card and no spinner while the check runs', (
    tester,
  ) async {
    final app = AppHarness([readyMovie]);
    app.backgroundWarningPermission
      ..access = BackgroundWarningAccess.notRequested
      ..isPending = true;
    await app.pump(tester);
    await app.openMovie(tester, readyMovie.title);
    await openReadyScreen(tester);

    expect(_card, findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    app.backgroundWarningPermission.answer();
    await tester.pumpAndSettle();

    expect(_card, findsOneWidget);
  });

  for (final access in BackgroundWarningAccess.values) {
    testWidgets('AC-26: Start and Test vibration work when ${access.name}', (
      tester,
    ) async {
      final app = await openReady(tester, backgroundAccess: access);

      await tester.ensureVisible(testButton);
      await tapAndSettle(tester, testButton);
      expect(app.hapticDevice.vibrations, 1);
      await tapAndSettle(tester, startButton);

      expect(app.clock.isRunning, isTrue);
      expect(find.byType(ScareCountdownHero), findsOneWidget);
      expect(_card, findsNothing);
    });
  }

  testWidgets('AC-27: each Ready visit checks again', (tester) async {
    final app = await openReady(
      tester,
      backgroundAccess: BackgroundWarningAccess.denied,
    );
    _expectShows(NotificationStatusMessage.denied);

    app.backgroundWarningPermission.access = BackgroundWarningAccess.allowed;
    await _visitReadyAgain(tester);

    expect(app.backgroundWarningPermission.checks, 2);
    _expectShows(NotificationStatusMessage.allowed);
  });

  testWidgets('AC-28: a denial shows at once and on later visits, no popup', (
    tester,
  ) async {
    final app = await openReady(
      tester,
      backgroundAccess: BackgroundWarningAccess.notRequested,
    );
    app.backgroundWarningPermission.accessAfterRequest =
        BackgroundWarningAccess.denied;

    await tapAndSettle(tester, _turnOn);
    _expectShows(NotificationStatusMessage.denied);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(Dialog), findsNothing);

    await _visitReadyAgain(tester);

    _expectShows(NotificationStatusMessage.denied);
    expect(_turnOn, findsNothing);
  });
}
