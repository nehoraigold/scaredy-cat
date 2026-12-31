import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import 'end_movie_harness.dart';

const _noisyCalls = ['SystemSound.play', 'HapticFeedback.vibrate'];

void main() {
  final dismissals = <String, Future<void> Function(WidgetTester)>{
    'Keep watching': (tester) => tester.tap(keepWatching),
    'a scrim tap': (tester) => tester.tapAt(const Offset(20, 20)),
    'a swipe down': (tester) =>
        tester.fling(endSheet, const Offset(0, 600), 2000),
    'Back': (tester) async => tester.binding.handlePopRoute(),
  };
  for (final MapEntry(key: name, value: dismiss) in dismissals.entries) {
    testWidgets('AC-4: $name closes the sheet and keeps the movie', (
      tester,
    ) async {
      final app = await startWatching(tester, endMovie);
      await openEndSheet(tester);
      app.clock.tickAt(seconds(30));

      await dismiss(tester);
      await tester.pumpAndSettle();

      expect(endSheet, findsNothing);
      expect(find.byType(MovieScreen), findsOneWidget);
      expect(selectionOf(tester).value, same(endMovie));
      expect(playbackOf(tester).status, PlaybackStatus.playing);
      expect(playbackOf(tester).elapsed, seconds(30));
    });
  }

  testWidgets('AC-9: the menu is a 48 dp button after the title, '
      'and gives no feedback', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await startWatching(tester, endMovie);
    final calls = recordPlatformCalls(tester);

    final size = tester.getSize(endMenu);
    expect(size.width, greaterThanOrEqualTo(kMinInteractiveDimension));
    expect(size.height, greaterThanOrEqualTo(kMinInteractiveDimension));
    for (final label in [
      EndMovieMenuButton.moreLabel,
      EndMovieMenuButton.endLabel,
    ]) {
      if (label == EndMovieMenuButton.endLabel) await openEndMenu(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(label: label, isButton: true),
      );
      final labels = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          node.label,
      ];
      expect(
        labels.indexOf(label),
        greaterThan(labels.indexOf(endMovie.title)),
      );
    }

    await tester.tap(endMenu);
    await tester.pumpAndSettle();
    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();
    expect(app.tapFeedback.tapCount, 0);
    expect(app.hapticDevice.vibrations, 0);
    expect(calls, isNot(contains(anyOf(_noisyCalls))));
    handle.dispose();
  });

  testWidgets('AC-10: pause and the skip arrows never open the sheet', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, seconds(40));

    for (final control in [
      skipBack,
      skipForward,
      find.byType(PlaybackControl),
    ]) {
      await tester.tap(control);
      await tester.pumpAndSettle();
    }

    expect(endSheet, findsNothing);
    expect(
      tester.getRect(endMenu).bottom,
      lessThan(tester.getRect(skipForward).top),
    );
  });

  testWidgets('AC-28: a double tap on End movie pops once', (tester) async {
    await startWatching(tester, endMovie);
    await openEndSheet(tester);

    await tester.tap(confirmEnd);
    await tester.tap(confirmEnd, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
  });

  testWidgets('AC-28: a double tap on Back to movies pops once', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, endRuntime);

    await tester.tap(backToMovies);
    await tester.tap(backToMovies, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
  });

  testWidgets('AC-29, #312 E-2: a double tap on End movie opens one sheet', (
    tester,
  ) async {
    await startWatching(tester, endMovie);
    await openEndMenu(tester);

    await tester.tap(endMenu);
    await tester.tap(endMenu, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(endSheet, findsOneWidget);
  });
}
