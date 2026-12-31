import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import 'now_playing_bar_harness.dart';

final _pauseIcon = find.byIcon(Icons.pause_rounded);
final _checkIcon = find.byIcon(Icons.check_circle_outline_rounded);
final _timeLike = find.textContaining(RegExp(r'^\d+:\d\d'));

void main() {
  testWidgets('AC-2: paused keeps the time, frozen in white, with no icon', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.paused, secondsLeft(125));

    expect(find.text('Paused'), findsOneWidget);
    expect(find.text(barTitle), findsOneWidget);
    expect(_pauseIcon, findsNothing);
    expect(textColor(tester, '02:05'), barScheme(tester).onSurface);
  });

  testWidgets('AC-2: paused under 10 s keeps the time white', (tester) async {
    await pumpBar(tester, PlaybackStatus.paused, secondsLeft(7));

    expect(find.text('Paused'), findsOneWidget);
    expect(textColor(tester, '00:07'), barScheme(tester).onSurface);
  });

  testWidgets('AC-2: paused after the last scare shows no time', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.paused, null);

    expect(find.text('Paused'), findsOneWidget);
    expect(_timeLike, findsNothing);
  });

  testWidgets('AC-3: playing shows the time in the hero format', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));
    expect(find.text('Next scare in'), findsOneWidget);
    expect(find.text(barTitle), findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(3725));
    expect(find.text('1:02:05'), findsOneWidget);
  });

  testWidgets('AC-4: under 10 s is "Jump scare now" in the error color', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(10));
    await tester.pumpAndSettle();
    expect(find.text('Next scare in'), findsOneWidget);
    expect(textColor(tester, '00:10'), barScheme(tester).onSurface);

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(9));
    await tester.pumpAndSettle();
    expect(find.text('Jump scare now'), findsOneWidget);
    expect(textColor(tester, '00:09'), barScheme(tester).error);
  });

  testWidgets('AC-5: no more warnings has no trailing value', (tester) async {
    await pumpBar(tester, PlaybackStatus.playing, null);

    expect(find.text('No more warnings'), findsOneWidget);
    expect(find.text(barTitle), findsOneWidget);
    expect(_timeLike, findsNothing);
    expect(_pauseIcon, findsNothing);
    expect(_checkIcon, findsNothing);
  });

  testWidgets('AC-6, #199 AC-11: finished shows the label and a check', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.finished, secondsLeft(42));

    expect(find.text('The movie is over'), findsOneWidget);
    expect(find.text(barTitle), findsOneWidget);
    expect(_timeLike, findsNothing);
    expect(tester.widget<Icon>(_checkIcon).color, barScheme(tester).secondary);
  });

  testWidgets('E-1: a very long title ellipsizes on one line', (tester) async {
    final title = 'The Longest Haunted House Movie Title ' * 4;
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(42),
      title: title,
    );

    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.text(title));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('E-4: a scare due now reads 00:00, never negative', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(0));

    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Jump scare now'), findsOneWidget);
  });
}
