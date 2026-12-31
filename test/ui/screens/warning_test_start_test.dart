import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_countdown.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_start.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'settings_screen_harness.dart';
import 'warning_test_harness.dart';

const _send = WarningTestActions.sendLabel;

void main() {
  testWidgets('AC-8: with access allowed, Start shows the intro, steps, note '
      'and a primary Send', (tester) async {
    await pumpWarningTest(tester);

    expect(find.text(WarningTestScreen.title), findsOneWidget);
    expect(find.text(WarningTestStart.intro), findsOneWidget);
    for (final step in WarningTestStart.steps) {
      expect(find.text(step), findsOneWidget);
    }
    expect(WarningTestStart.steps.first, 'Tap Send test warning.');
    expect(WarningTestStart.steps.last, 'Wait about 10 seconds.');
    expect(find.text(WarningTestStart.note), findsOneWidget);
    expect(find.widgetWithText(PrimaryActionButton, _send), findsOneWidget);
    expect(find.byType(NotificationStatusCard), findsNothing);
  });

  testWidgets('AC-8: while a movie plays, the test has no now-playing bar', (
    tester,
  ) async {
    final app = AppHarness([SampleMovies.haunting])
      ..settingsMenu = menuFor(WarningDestination.phone);
    await app.pump(tester);
    await app.openMovie(tester, SampleMovies.haunting.title);
    await watchMovie(tester);
    await app.systemBack(tester);
    await tapBarTab(tester, 'Settings');
    await openArea(tester, WarningsArea.title);
    expect(find.byType(NowPlayingBar), findsOneWidget);

    await openWarningTest(tester);

    expect(find.byType(NowPlayingBar), findsNothing);
  });

  testWidgets('AC-9: while access is unknown, no card and no Send; Send '
      'appears once it is allowed', (tester) async {
    final app = await pumpWarningsFor(tester);
    app.backgroundWarningPermission.isPending = true;
    await openWarningTest(tester);

    expect(find.byType(NotificationStatusCard), findsNothing);
    expect(find.text(_send), findsNothing);
    expect(find.text(WarningTestStart.intro), findsOneWidget);

    app.backgroundWarningPermission.answer();
    await tester.pumpAndSettle();
    expect(find.text(_send), findsOneWidget);
  });

  testWidgets('AC-10: not asked shows the card with Turn on and no Send; '
      'granting shows Send', (tester) async {
    final app = await pumpWarningTest(
      tester,
      access: BackgroundWarningAccess.notRequested,
    );

    expect(find.text(NotificationStatusMessage.notRequested.text), findsOne);
    expect(find.text(_send), findsNothing);

    await tester.tap(find.text(NotificationStatusMessage.turnOnLabel));
    await tester.pumpAndSettle();

    expect(app.backgroundWarningPermission.requests, 1);
    expect(find.text(_send), findsOneWidget);
    expect(find.byType(NotificationStatusCard), findsNothing);
  });

  testWidgets('AC-11: denied shows the blocked warning, no Send and sends '
      'nothing', (tester) async {
    final app = await pumpWarningTest(
      tester,
      access: BackgroundWarningAccess.denied,
    );

    expect(find.text(NotificationStatusMessage.denied.text), findsOneWidget);
    expect(find.text(_send), findsNothing);
    expect(app.warningTestSender.calls, isEmpty);
  });

  testWidgets('AC-12: Send records one test and shows Waiting; a second tap '
      'sends nothing more', (tester) async {
    final app = await pumpWarningTest(tester);

    await tester.tap(find.text(_send));
    await tester.tap(find.text(_send), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(app.warningTestSender.sends, hasLength(1));
    expect(find.text(WarningTestCountdown.lockNow), findsOneWidget);
    await app.unmount(tester);
  });
}
