import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../find_back_button.dart';
import '../navigation/screen_slide_harness.dart';
import 'ready_screen_harness.dart';

final _ready = find.byType(ReadyScreen);

/// Counts the playback controller's notifications from now on.
int Function() _countNotifications(WidgetTester tester) {
  var count = 0;
  playbackOf(tester).addListener(() => count++);
  return () => count;
}

void main() {
  testWidgets('AC-15: Start shows the timer below and fades Ready out in '
      'place over fade', (tester) async {
    final app = await openReady(tester);
    final notifications = _countNotifications(tester);

    await tester.tap(startButton);
    await tester.pump();
    expect(app.clock.isRunning, isTrue);
    expect(notifications(), 1);
    expect(find.byType(MovieTimerLayout), findsOneWidget);

    for (var frame = 0; frame < 3; frame++) {
      expect(slideOffset(tester, _ready), 0);
      await tester.pump(AppMotion.fade ~/ 3);
    }
    expect(slideOpacity(tester, _ready), 0);
    await tester.pumpAndSettle();
    expect(_ready, findsNothing);
    expect(find.byType(MovieTimerLayout), findsOneWidget);
  });

  testWidgets('AC-16: a double tap on Start starts once and pops only Ready', (
    tester,
  ) async {
    await openReady(tester);
    final notifications = _countNotifications(tester);

    await tester.tap(startButton);
    await tester.tap(startButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(notifications(), 1);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(tester.state<NavigatorState>(find.byType(Navigator)).canPop(), true);
  });

  testWidgets('AC-17: Ready\'s back button still slides back out', (
    tester,
  ) async {
    await openReady(tester);

    await tester.tap(find.descendant(of: _ready, matching: screenBackButton));
    await tester.pump();
    await tester.pump(halfFade);

    final offset = slideOffset(tester, _ready);
    expect(isStrictlyBetween(offset, 0, AppMotion.slideOffset), isTrue);
    await tester.pumpAndSettle();
    expect(_ready, findsNothing);
  });
}
