import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/warning_test_offer_card.dart';

import '../app_harness.dart';
import '../watch_movie.dart';
import 'ready_screen_harness.dart';

const _allowed = BackgroundWarningAccess.allowed;

void _expectNoVibrationTest() {
  for (final text in ['Test vibration', 'I felt it', "I didn't"]) {
    expect(find.text(text), findsNothing, reason: text);
  }
}

void main() {
  for (final isUnavailable in [false, true]) {
    testWidgets('AC-1: no vibration test, unavailable: $isUnavailable', (
      tester,
    ) async {
      await openReady(
        tester,
        backgroundAccess: _allowed,
        isUnavailable: isUnavailable,
      );

      _expectNoVibrationTest();
    });
  }

  testWidgets('AC-2: with the offer showing, Start starts the timer with no '
      'test step', (tester) async {
    final app = await openReady(tester, backgroundAccess: _allowed);
    expect(offerCard, findsOneWidget);

    await tapAndSettle(tester, startButton);

    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
    _expectNoVibrationTest();
  });

  testWidgets('AC-4: allowed and untested, the offer sits between the '
      'background warnings card and Start', (tester) async {
    await openReady(tester, backgroundAccess: _allowed);

    expect(find.text(WarningTestOfferCard.message.text), findsOneWidget);
    expect(
      WarningTestOfferCard.message.text,
      'Make sure you will feel warnings with your phone locked.',
    );
    expect(testWarningsButton, findsOneWidget);
    expect(notNowButton, findsOneWidget);
    final notificationBottom = tester
        .getBottomLeft(find.byType(NotificationStatusCard))
        .dy;
    expect(tester.getTopLeft(offerCard).dy, greaterThan(notificationBottom));
    await tester.ensureVisible(offerCard);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(offerCard).dy,
      lessThan(tester.getTopLeft(startButton).dy),
    );
  });

  for (final access in [
    BackgroundWarningAccess.notRequested,
    BackgroundWarningAccess.denied,
  ]) {
    testWidgets('AC-5: ${access.name} shows only the background warnings '
        'card', (tester) async {
      await openReady(tester, backgroundAccess: access);

      expect(find.byType(NotificationStatusCard), findsOneWidget);
      expect(offerCard, findsNothing);
    });
  }

  testWidgets('AC-6: allowing notifications shows the on text and the offer '
      'in the same visit', (tester) async {
    final app = await openReady(
      tester,
      backgroundAccess: BackgroundWarningAccess.notRequested,
    );
    app.backgroundWarningPermission.accessAfterRequest = _allowed;

    await tapAndSettle(
      tester,
      find.text(NotificationStatusMessage.turnOnLabel),
    );

    expect(
      find.text(
        'Background warnings are on. You will still be warned if you leave '
        'the app or lock the screen.',
      ),
      findsOneWidget,
    );
    expect(offerCard, findsOneWidget);
  });

  for (final isUnavailable in [true, false]) {
    testWidgets('AC-11: the unavailable card shows only when the phone '
        "can't vibrate ($isUnavailable)", (tester) async {
      await openReady(tester, isUnavailable: isUnavailable);
      final card = find.text(HapticStatusMessage.unavailable.text);

      expect(card, isUnavailable ? findsOneWidget : findsNothing);
      if (isUnavailable) expectCardShows(HapticStatusMessage.unavailable);
      _expectNoVibrationTest();
    });
  }

  testWidgets('AC-12: on web and desktop no offer and no background '
      'warnings card, and Start works', (tester) async {
    final app = await openReady(tester, destination: WarningDestination.none);

    expect(offerCard, findsNothing);
    expect(find.byType(NotificationStatusCard), findsNothing);
    await tapAndSettle(tester, startButton);
    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('E-1: no offer while the check runs, and none flashes before '
      'a denial', (tester) async {
    final app = AppHarness([readyMovie]);
    app.backgroundWarningPermission
      ..access = BackgroundWarningAccess.denied
      ..isPending = true;
    await app.pump(tester);
    await app.openMovie(tester, readyMovie.title);
    await openReadyScreen(tester);
    expect(offerCard, findsNothing);

    app.backgroundWarningPermission.answer();
    await tester.pump();
    expect(offerCard, findsNothing);
    await tester.pumpAndSettle();
    expect(offerCard, findsNothing);
  });

  testWidgets('E-9: Test warnings and Not now are read as buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openReady(tester, backgroundAccess: _allowed);

    for (final label in [
      WarningTestOfferCard.testLabel,
      WarningTestOfferCard.notNowLabel,
    ]) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(label: label, isButton: true, hasTapAction: true),
        reason: label,
      );
    }
    handle.dispose();
  });
}
