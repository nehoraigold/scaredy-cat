import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/scare_at.dart';
import '../navigation/now_playing_harness.dart';
import 'content_labels_harness.dart';
import 'movie_page_harness.dart';

final _page = find.byType(MovieIdleLayout);
final _watch = find.text(MovieScreen.watchLabel);
final _sheetHeading = find.text(ContentLabelSheet.heading);

/// Every way to close the sheet, by name.
final _closings = <String, Future<void> Function(WidgetTester tester)>{
  'Close': (tester) => tester.tap(closeSheetButton),
  'a tap outside': (tester) => tester.tapAt(const Offset(10, 10)),
  'a swipe down': (tester) => tester.timedDrag(
    _sheetHeading,
    Offset(0, tester.getSize(labelSheet).height),
    const Duration(seconds: 1),
  ),
  'system Back': (tester) => tester.binding.handlePopRoute(),
};

void main() {
  testWidgets('#394 AC-26: tapping any tag lists every name once, in order', (
    tester,
  ) async {
    await openLabelsPage(tester, manyNames);

    await tester.tap(tagOf(manyNames.first));
    await tester.pumpAndSettle();

    expect(textsIn(tester, labelSheet), [
      ContentLabelSheet.heading,
      ...manyNames,
      ContentLabelSheet.closeLabel,
    ]);
  });

  for (final MapEntry(key: name, value: close) in _closings.entries) {
    testWidgets('#394 AC-28: $name closes only the sheet', (tester) async {
      await openLabelsPage(tester, manyNames);
      final rows = shownTagRows(tester);
      final tags = tester.getRect(labelTags);
      await openLabelSheet(tester);

      await close(tester);
      await tester.pumpAndSettle();

      expect(labelSheet, findsNothing);
      expect(_page, findsOneWidget);
      expect(shownTagRows(tester), rows);
      expect(tester.getRect(labelTags), tags);
    });
  }

  testWidgets('#394 AC-29: two taps on the tags in one frame open one sheet', (
    tester,
  ) async {
    await openLabelsPage(tester, manyNames);

    await tester.tap(labelTags);
    await tester.tap(labelTags, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(labelSheet, findsOneWidget);

    await tester.tap(closeSheetButton);
    await tester.pumpAndSettle();
    expect(labelSheet, findsNothing);
  });

  testWidgets('#394 AC-29: two taps on Close in one frame keep the page', (
    tester,
  ) async {
    await openLabelsPage(tester, manyNames);
    await openLabelSheet(tester);

    await tester.tap(closeSheetButton);
    await tester.tap(closeSheetButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(labelSheet, findsNothing);
    expect(_page, findsOneWidget);
  });

  testWidgets('#394 AC-29: Watch Movie, then the tags in the same frame, '
      'opens only Ready', (tester) async {
    await openLabelsPage(tester, manyNames);

    await tester.tap(_watch);
    await tester.tap(labelTags, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(ReadyScreen), findsOneWidget);
    expect(labelSheet, findsNothing);
  });

  testWidgets('#394 AC-30: opening and closing the sheet is silent', (
    tester,
  ) async {
    final app = await openLabelsPage(tester, manyNames);
    final calls = PlatformCallRecorder.start(tester);

    await openLabelSheet(tester);
    await tester.tap(closeSheetButton);
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 0);
    expect(app.hapticDevice.vibrations, 0);
    expect(app.alert.warned, isEmpty);
    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty);
  });

  testWidgets('#394 AC-31: a playing movie still warns under the sheet', (
    tester,
  ) async {
    final movie = movieWithScaresAt('Movie A', [seconds(5), seconds(4000)]);
    final app = await playThenLeave(tester, movie: movie, elapsed: seconds(1));
    await pushLabelsPage(tester, manyNames);
    await openLabelSheet(tester);
    expect(app.alert.warned, isEmpty);

    app.clock.tickAt(seconds(5));
    await tester.pump();
    expect(app.alert.warned, [movie.jumpScares.first]);
    expect(labelSheet, findsOneWidget);

    await tester.tap(closeSheetButton);
    await tester.pumpAndSettle();
    expect(playbackOf(tester).isPlaying, isTrue);
    expect(app.alert.warned, hasLength(1));
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#394 AC-32: with $name the sheet comes and goes at once', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await openLabelsPage(tester, manyNames);

      await tester.tap(labelTags);
      await tester.pump();
      final firstFrame = tester.getRect(_sheetHeading);
      await tester.pumpAndSettle();
      expect(tester.getRect(_sheetHeading), firstFrame);

      await tester.tap(closeSheetButton);
      await tester.pump();
      expect(labelSheet, findsNothing);
    });
  }

  testWidgets('#394 AC-34: a sheet taller than the screen scrolls to Close', (
    tester,
  ) async {
    await openLabelsPage(tester, [
      for (var copy = 1; copy <= 3; copy++)
        for (final name in manyNames) '$name $copy',
    ], textScale: 2);
    await tester.tap(labelTags);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final scrollable = find.descendant(
      of: labelSheet,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.scrollUntilVisible(
      closeSheetButton,
      200,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(closeSheetButton);
    await tester.pumpAndSettle();

    expect(labelSheet, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
