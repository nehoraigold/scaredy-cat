import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import 'component_harness.dart';

ScareCountdown secondsToScare(int value) =>
    ScareCountdown.until(seconds(value), elapsed: Duration.zero);

/// The hero in its readout box inside the ring at full size, as on the
/// timer.
Widget heroInReadout(
  PlaybackStatus status,
  ScareCountdown? countdown, {
  Duration elapsed = Duration.zero,
  ScareFilter scareFilter = ScareFilter.all,
}) => SizedBox.fromSize(
  size: AppTimerLayout.timerReadout,
  child: ScareCountdownHero(
    phase: PlaybackPhase.of(status, countdown),
    countdown: countdown,
    elapsed: elapsed,
    scareFilter: scareFilter,
  ),
);

Future<void> pumpHero(
  WidgetTester tester,
  PlaybackStatus status,
  ScareCountdown? countdown, {
  Duration elapsed = Duration.zero,
  double textScale = 1,
  ScareFilter scareFilter = ScareFilter.all,
}) => pumpComponent(
  tester,
  heroInReadout(status, countdown, elapsed: elapsed, scareFilter: scareFilter),
  textScale: textScale,
);
