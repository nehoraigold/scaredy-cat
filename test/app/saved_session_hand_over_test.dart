import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'saved_session_app.dart';

void main() {
  Future<SavedSessionApp> playingAtOneMinute(WidgetTester tester) async {
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, seconds(60));
    return app;
  }

  Future<Set<Duration>?> leftToNotifications(SavedSessionApp app) async =>
      (await app.saved())?.warned.byNotification;

  // The return after a notification fired is in
  // test/application/session_keeper_playback_test.dart: the app's background
  // warnings read the real time, which a widget test can't move.
  testWidgets('AC-10: leaving saves the scares notifications took over, and '
      'returning takes them back', (tester) async {
    final app = await playingAtOneMinute(tester);

    app.harness.appUse.leave();
    await tester.pumpAndSettle();
    expect(await leftToNotifications(app), {firstScare, secondScare});

    app.harness.appUse.comeBack();
    await tester.pumpAndSettle();
    expect(await leftToNotifications(app), isEmpty);
  });

  testWidgets('AC-11: scares are the app\'s until the scheduler answers', (
    tester,
  ) async {
    final app = await playingAtOneMinute(tester);
    final scheduler = app.harness.backgroundWarningScheduler
      ..holdsAnswers = true;

    app.harness.appUse.leave();
    await tester.pumpAndSettle();
    expect(await leftToNotifications(app), isEmpty);

    scheduler.answer(0, scheduler.pending);
    await tester.pumpAndSettle();
    expect(await leftToNotifications(app), {firstScare, secondScare});
  });

  testWidgets('AC-11: scares stay the app\'s when no notification can come', (
    tester,
  ) async {
    final app = await playingAtOneMinute(tester);
    app.harness.backgroundWarningScheduler.accept = (_) => const [];

    app.harness.appUse.leave();
    await tester.pumpAndSettle();

    expect(await leftToNotifications(app), isEmpty);
  });

  testWidgets('AC-11: leaving a paused movie writes nothing', (tester) async {
    final app = await playingAtOneMinute(tester);
    await app.tapPlayPause(tester);
    app.store.calls.clear();

    app.harness.appUse.leave();
    await tester.pumpAndSettle();

    expect(app.store.calls, isEmpty);
  });
}
