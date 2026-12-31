import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'now_playing_harness.dart';
import 'now_playing_slot_motion_harness.dart';

void main() {
  testWidgets('AC-19: start, end and start again within a fade', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    final restingHeight = slotHeight(tester);

    await endSession(tester, app);
    await tester.pump(AppMotion.fade ~/ 4);
    await startSession(tester);
    await tester.pump(AppMotion.fade ~/ 4);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(nowPlayingBar, findsOneWidget);
    expect(barOpacity(tester), 1);
    expect(slotHeight(tester), restingHeight);
  });

  testWidgets('AC-20: ending halfway through the rise just fades out', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    await endSession(tester, app);
    await tester.pumpAndSettle();

    await startSession(tester);
    await tester.pump(halfFade);
    app.clock.tickAt(const Duration(seconds: 5000));
    tester.element(find.byType(MaterialApp)).read<MovieSelection>().clear();
    await tester.pump();
    await tester.pump(AppMotion.fade);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(nowPlayingBar, findsNothing);
    expect(slotHeight(tester), 0);
  });

  testWidgets('AC-21: turning reduce motion on mid-animation is safe', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    await endSession(tester, app);
    await tester.pumpAndSettle();

    await startSession(tester);
    await tester.pump(halfFade);
    reduceMotion(tester);
    await tester.pump();
    await endSession(tester, app);

    expect(tester.takeException(), isNull);
    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('AC-22: large text on a narrow screen never overflows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await playThenLeave(tester);

    await endSession(tester, app);
    await tester.pump(halfFade);
    await tester.pumpAndSettle();
    await startSession(tester);
    await tester.pump(halfFade);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(nowPlayingBar, findsOneWidget);
  });

  testWidgets('AC-23: with one bar leaving and another entering, only the '
      'new one takes taps and is announced', (tester) async {
    final semantics = tester.ensureSemantics();
    await playThenLeave(tester);

    await switchToOther(tester);
    expect(nowPlayingBar, findsNWidgets(2));
    expect(barSemantics, findsOne);
    expect(
      find.semantics.byLabel(RegExp('^Now playing: ${otherMovie.title}')),
      findsOne,
    );

    await tester.tap(nowPlayingBar.last);
    await tester.pumpAndSettle();
    final screen = tester.widget<MovieScreen>(find.byType(MovieScreen));
    expect(screen.movie.title, otherMovie.title);
    semantics.dispose();
  });
}
