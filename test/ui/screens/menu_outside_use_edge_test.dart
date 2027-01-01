import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import 'end_movie_harness.dart';
import 'menu_outside_use_harness.dart';
import 'ring_steps_harness.dart';
import 'skip_arrows_harness.dart';
import 'timer_nodes.dart';

void main() {
  testWidgets('AC-14: two ring steps in one frame both move, and the menu '
      'closes', (tester) async {
    final app = await startAt(tester, minutes(10));
    await openEndMenu(tester);

    sendAction(tester, ringNode, SemanticsAction.increase);
    await activate(tester, ringNode, SemanticsAction.increase);

    expect(tester.takeException(), isNull);
    expect(app.clock.elapsed, minutes(20));
    expectMenuClosed(tester);
  });

  testWidgets('AC-14: a ring step while the menu is opening closes it', (
    tester,
  ) async {
    final app = await startAt(tester, minutes(10));
    await tester.tap(endMenu);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);

    await activate(tester, ringNode, SemanticsAction.increase);

    expect(app.clock.elapsed, minutes(15));
    expectMenuClosed(tester);
  });

  testWidgets('AC-14: a ring step closes the menu again once it is reopened, '
      'and then one system Back leaves', (tester) async {
    final app = await startAt(tester, minutes(10));
    for (final landed in [minutes(15), minutes(20)]) {
      await openEndMenu(tester);
      expect(isMenuOpen(tester), isTrue);
      await activate(tester, ringNode, SemanticsAction.increase);
      expect(app.clock.elapsed, landed);
      expectMenuClosed(tester);
    }

    await app.systemBack(tester);

    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('AC-14: a decrease from 0:02:00 stops at 0:00:00 and closes the '
      'menu', (tester) async {
    final app = await startAt(tester, minutes(2));
    await openEndMenu(tester);

    await activate(tester, ringNode, SemanticsAction.decrease);

    expect(app.clock.elapsed, Duration.zero);
    expectMenuClosed(tester);
  });

  testWidgets('AC-14: a forward arrow that finishes the movie leaves no menu', (
    tester,
  ) async {
    await startSkippingAt(tester, seconds(177));
    await openEndMenu(tester);

    await activate(
      tester,
      find.semantics.byLabel(skipLabels.last),
      SemanticsAction.tap,
    );

    expect(backToMovies, findsOneWidget);
    expect(endMenu, findsNothing);
  });

  for (final (state, isOpen) in menuStates) {
    testWidgets("AC-14: with the menu $state, pausing at the last scare's time "
        'repeats no warning', (tester) async {
      final app = await startSkippingAt(tester, seconds(120));
      await startListening(tester, app, isOpen: isOpen);

      await activate(tester, playPauseNode, SemanticsAction.tap);

      expect(app.clock.isRunning, isFalse);
      expect(warnings(app), [seconds(120)]);
      expectMenuClosed(tester);
    });
  }
}
