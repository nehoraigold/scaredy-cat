import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/long_movies.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import 'dot_drag_harness.dart';

typedef _Interruption = Future<void> Function(
  WidgetTester tester,
  AppHarness app,
  DotFinger finger,
);

final _interruptions = <String, _Interruption>{
  'a cancelled pointer': (_, _, finger) => finger.cancel(),
  'leaving the app': (_, app, _) async => leaveApp(app),
  'system Back': (tester, app, _) => app.systemBack(tester),
};

final _timer = find.byType(MovieTimerLayout);

void main() {
  for (final MapEntry(key: name, value: interrupt) in _interruptions.entries) {
    for (final turns in [0.0, 0.3]) {
      testWidgets('#404 AC-23: after $name, turned by $turns, the timer is as '
          'if never grabbed', (tester) async {
        final app = await startOnPhone(tester, minutes(9, 50));
        final finger = await DotFinger.hold(tester);
        await finger.turn(turns);
        await interrupt(tester, app, finger);
        await tester.pumpAndSettle();

        expectNotHeld(tester);
        expect(_timer, findsOneWidget);
        expect(app.clock.elapsed, minutes(9, 50));

        if (name != 'a cancelled pointer') {
          await finger.turn(0.1);
          await finger.release();
        }
        comeBackToApp(app);
        expectNotHeld(tester);
        expect(app.clock.elapsed, minutes(9, 50));

        await tickTo(tester, app, minutes(9, 57));
        expect(warnedTimes(app), [minutes(10)]);

        final again = await DotFinger.hold(tester);
        expect(isHeld(tester), isTrue);
        await again.release();
        await app.systemBack(tester);
        expect(_timer, findsNothing);
      });
    }
  }

  testWidgets('#404 AC-24: a timer popped while held lets go, and the next '
      'scare warns', (tester) async {
    final app = await startOnPhone(tester, minutes(9, 50));
    final finger = await DotFinger.hold(tester);
    await finger.turn(0.3);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_timer, findsNothing);
    expect(isHeld(tester), isFalse);
    await tickTo(tester, app, minutes(9, 57));
    expect(warnedTimes(app), [minutes(10)]);
  });

  testWidgets('#404 AC-24: a timer removed at once while held lets go', (
    tester,
  ) async {
    await startOnPhone(tester, minutes(9, 50));
    await DotFinger.hold(tester);

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.removeRoute(ModalRoute.of(tester.element(_timer))!);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(isHeld(tester), isFalse);
  });

  testWidgets('#404 AC-24: unmounting the app while held throws nothing', (
    tester,
  ) async {
    final app = await startOnPhone(tester, minutes(9, 50));
    final finger = await DotFinger.hold(tester);
    await finger.turn(0.3);

    await app.unmount(tester);

    expect(tester.takeException(), isNull);
  });
}
