import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';

import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import 'end_movie_harness.dart';
import 'menu_outside_use_harness.dart';
import 'skip_arrows_harness.dart';
import 'timer_nodes.dart';

final _endMovieNode = find.semantics.byLabel(EndMovieMenuButton.endLabel);

void main() {
  testWidgets('AC-7: End movie opens the sheet, and "Keep watching" returns to '
      'the open menu', (tester) async {
    await startSkippingAt(tester, seconds(40));
    await openEndMenu(tester);

    await activate(tester, _endMovieNode, SemanticsAction.tap);
    expect(endSheet, findsOneWidget);

    await tester.tap(keepWatching);
    await tester.pumpAndSettle();
    expect(endSheet, findsNothing);
    expect(isMenuOpen(tester), isTrue);
  });

  testWidgets("AC-7: the menu's dismiss action only closes it", (tester) async {
    final app = await startSkippingAt(tester, seconds(40));
    final announced = await startListening(tester, app, isOpen: true);

    await activate(tester, _endMovieNode, SemanticsAction.dismiss);

    expectMenuClosed(tester);
    expectTimer(app, elapsed: seconds(40), isRunning: true, haptics: 0);
    expect(announced, isEmpty);
  });

  testWidgets('AC-8: moving screen reader focus leaves the menu open', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(40));
    final announced = await startListening(tester, app, isOpen: true);

    for (final node in [
      ringNode,
      playPauseNode,
      find.semantics.byLabel(skipLabels.last),
    ]) {
      await activate(tester, node, SemanticsAction.didGainAccessibilityFocus);
      await activate(tester, node, SemanticsAction.didLoseAccessibilityFocus);
    }

    expect(isMenuOpen(tester), isTrue);
    expectTimer(app, elapsed: seconds(40), isRunning: true, haptics: 0);
    expect(announced, isEmpty);
  });

  for (final (name, target) in [
    ('play/pause', find.byType(PlaybackControl)),
    ('the ring', find.byType(ElapsedLine)),
  ]) {
    testWidgets('AC-15: a touch on $name only closes the menu', (tester) async {
      final app = await startSkippingAt(tester, seconds(40));
      final announced = await startListening(tester, app, isOpen: true);

      await tester.tap(target, warnIfMissed: false);
      await tester.pumpAndSettle();

      expectMenuClosed(tester);
      expectTimer(app, elapsed: seconds(40), isRunning: true, haptics: 0);
      expect(announced, isEmpty);
    });
  }
}
