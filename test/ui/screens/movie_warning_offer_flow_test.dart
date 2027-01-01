import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../app_harness.dart';
import '../find_back_button.dart';
import '../watch_movie.dart';
import 'ready_screen_harness.dart';
import 'settings_screen_harness.dart';
import 'warning_test_harness.dart';

typedef _Labels = WarningTestActions;

Future<AppHarness> _openOffer(WidgetTester tester) =>
    openReady(tester, backgroundAccess: BackgroundWarningAccess.allowed);

Future<void> _openTest(WidgetTester tester) =>
    tapAndSettle(tester, testWarningsButton);

/// Leaves Ready for its Movie screen, then opens Ready again.
Future<void> _visitAgain(WidgetTester tester) async {
  await tapAndSettle(tester, screenBackButton);
  await tapAndSettle(tester, find.text(MovieScreen.watchLabel));
}

/// Starts a new app run over the same stored values and opens Ready.
Future<void> _restartToReady(WidgetTester tester, AppHarness app) async {
  await app.remount(tester);
  await app.openMovie(tester, readyMovie.title);
  await openReadyScreen(tester);
}

void main() {
  testWidgets('AC-7: Test warnings opens the test over Ready, and Back '
      'returns with the offer still there', (tester) async {
    await _openOffer(tester);

    await _openTest(tester);
    expect(testScreen, findsOneWidget);
    expect(find.text(WarningTestScreen.title), findsWidgets);

    await tapAndSettle(tester, screenBackButton);
    expect(find.byType(ReadyScreen), findsOneWidget);
    expect(offerCard, findsOneWidget);
  });

  for (final answer in [_Labels.yesLabel, _Labels.noLabel]) {
    testWidgets('AC-8: after "$answer" and Done, the offer is gone for good', (
      tester,
    ) async {
      final app = await _openOffer(tester);
      await _openTest(tester);
      await reachQuestion(tester, app);

      await tapAction(tester, answer);
      await tapAction(tester, _Labels.doneLabel);

      expect(find.byType(ReadyScreen), findsOneWidget);
      expect(offerCard, findsNothing);
      await _visitAgain(tester);
      expect(offerCard, findsNothing);
      await _restartToReady(tester, app);
      expect(offerCard, findsNothing);
    });
  }

  testWidgets('AC-9: Not now hides the offer at once and for good, and '
      'leaves the test untested', (tester) async {
    final app = await _openOffer(tester);

    await tester.tap(notNowButton);
    await tester.pump();

    expect(offerCard, findsNothing);
    expect(
      await app.preferenceStore.readBool(WarningTestOfferDismissal.key),
      isTrue,
    );
    expect(
      app.preferenceStore.containsKey(WarningTestResultPreference.key),
      isFalse,
    );
    await tester.pumpAndSettle();
    await _visitAgain(tester);
    expect(offerCard, findsNothing);
    await _restartToReady(tester, app);
    expect(offerCard, findsNothing);
  });

  testWidgets('AC-10: after Not now the test still works from Settings', (
    tester,
  ) async {
    final app = AppHarness([readyMovie])
      ..settingsMenu = menuFor(WarningDestination.phone);
    await openReady(
      tester,
      app: app,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );
    await tapAndSettle(tester, notNowButton);
    await app.systemBack(tester);
    await app.systemBack(tester);

    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, WarningsArea.title);
    await openWarningTest(tester);
    await sendTest(tester);

    expect(app.warningTestSender.sends, hasLength(1));
  });

  testWidgets('E-2: a failed Not now save hides the card quietly, and it '
      'comes back after a restart', (tester) async {
    final app = await _openOffer(tester);
    app.preferenceStore.failWrites = true;

    await tapAndSettle(tester, notNowButton);

    expect(offerCard, findsNothing);
    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
    app.preferenceStore.failWrites = false;
    await _restartToReady(tester, app);
    expect(offerCard, findsOneWidget);
  });

  testWidgets('E-3: two quick taps dismiss once, and push one test', (
    tester,
  ) async {
    await _openOffer(tester);
    await tester.tap(testWarningsButton);
    await tester.tap(testWarningsButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(testScreen, findsOneWidget);

    // A second pushed test would still be on top after one Back.
    await tapAndSettle(tester, screenBackButton);
    expect(testScreen, findsNothing);
    await tester.tap(notNowButton);
    await tester.tap(notNowButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(offerCard, findsNothing);
  });

  testWidgets('E-4: leaving the test unanswered keeps the offer', (
    tester,
  ) async {
    final app = await _openOffer(tester);
    await _openTest(tester);
    await sendTest(tester);

    await app.systemBack(tester);

    expect(offerCard, findsOneWidget);
  });

  testWidgets('E-5: a failed answer save keeps the offer', (tester) async {
    final app = await _openOffer(tester);
    await _openTest(tester);
    await reachQuestion(tester, app);
    app.preferenceStore.failWrites = true;

    await tapAction(tester, _Labels.yesLabel);
    await tapAction(tester, _Labels.doneLabel);

    expect(offerCard, findsOneWidget);
  });

  testWidgets('E-7: a permission revoked on the test screen changes nothing '
      'on Ready', (tester) async {
    final app = await _openOffer(tester);
    await _openTest(tester);
    app.backgroundWarningPermission.access = BackgroundWarningAccess.denied;

    await tapAndSettle(tester, screenBackButton);

    expect(find.text(NotificationStatusMessage.allowed.text), findsOneWidget);
    expect(find.text(NotificationStatusMessage.turnOnLabel), findsNothing);
    expect(offerCard, findsOneWidget);
  });
}
