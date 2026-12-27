import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';

import '../../fakes/scare_at.dart';
import 'component_harness.dart';

const barTitle = 'The Haunting';

ScareCountdown secondsLeft(int value) =>
    ScareCountdown.until(seconds(value), elapsed: Duration.zero);

/// Pumps a [NowPlayingBar] whose phase is derived from [status] and
/// [countdown] the way the app derives it.
Future<void> pumpBar(
  WidgetTester tester,
  PlaybackStatus status,
  ScareCountdown? countdown, {
  String title = barTitle,
  VoidCallback? onTap,
  double textScale = 1.0,
  double progress = 0.5,
}) => pumpComponent(
  tester,
  NowPlayingBar(
    title: title,
    phase: PlaybackPhase.of(status, countdown),
    countdown: countdown,
    progress: progress,
    onTap: onTap ?? () {},
  ),
  textScale: textScale,
);

Color? textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color ??
    DefaultTextStyle.of(tester.element(find.text(text))).style.color;

ColorScheme barScheme(WidgetTester tester) =>
    appTheme(tester, find.byType(NowPlayingBar)).colorScheme;
