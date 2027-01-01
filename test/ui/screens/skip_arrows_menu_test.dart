import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import '../record_platform_messages.dart';
import 'end_movie_harness.dart';
import 'skip_arrows_harness.dart';

void main() {
  for (final (state, second, arrow) in [
    ('an enabled', 40, skipForward),
    ('a disabled', 0, skipBack),
  ]) {
    testWidgets('#505 AC-22: with the menu open a tap on $state arrow only '
        'closes it, and the next tap forward moves', (tester) async {
      final app = await startSkippingAt(tester, seconds(second));
      final announced = recordAnnouncements(tester);
      await openEndMenu(tester);

      await tester.tap(arrow, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(isMenuOpen(tester), isFalse);
      expect(app.clock.elapsed, seconds(second));
      expect(app.tapFeedback.tapCount, 0);
      expect(announced, isEmpty);

      await tester.tap(skipForward);
      await tester.pumpAndSettle();
      expect(app.clock.elapsed, seconds(second + 5));
      expect(app.tapFeedback.tapCount, 1);
    });
  }

  testWidgets('#505 AC-22: with the menu open a screen reader activating an '
      'arrow moves the timer and closes the menu', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startSkippingAt(tester, seconds(40));
    await openEndMenu(tester);

    await activate(
      tester,
      find.semantics.byLabel(skipLabels.first),
      SemanticsAction.tap,
    );

    expect(app.clock.elapsed, seconds(35));
    expect(isMenuOpen(tester), isFalse);
    semantics.dispose();
  });

  testWidgets('#505 AC-22: with the menu open "<" still leaves in one tap', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(40));
    await openEndMenu(tester);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsNothing);
    expect(app.clock.elapsed, seconds(40));
  });
}
