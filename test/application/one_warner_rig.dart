import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/warnings/background_warnings.dart';
import 'package:scaredy_cat/application/warnings/preferred_scare_warnings.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/scare_at.dart';
import '../fakes/skipped_warning_check_builder.dart';

/// Scare A, whose warning is due at [warningA] with the rig's 10 s lead.
const scareA = Duration(minutes: 1, seconds: 40);
const warningA = Duration(minutes: 1, seconds: 30);

/// Scare B, whose warning is due at [warningB] with the rig's 10 s lead.
const scareB = Duration(minutes: 3, seconds: 20);
const warningB = Duration(minutes: 3, seconds: 10);

const oneMillisecond = Duration(milliseconds: 1);

/// The real playback, in-app warnings and background warnings together, over
/// fakes: the only way to see that each scare warns once. The movie has
/// [scareA] and [scareB] unless a test passes another, and the lead is 10 s.
class OneWarnerRig {
  OneWarnerRig({
    Movie? movie,
    this.lead = const Duration(seconds: 10),
    ScareFilter filter = ScareFilter.all,
  }) : selection = ValueNotifier(
         movie ?? movieWithScaresAt('Movie', [scareA, scareB]),
       ),
       leadTime = ValueNotifier(lead),
       scareFilter = ValueNotifier(filter) {
    playback = PlaybackController(
      selection: selection,
      clock: clock,
      warnings: PreferredScareWarnings(
        alert: alert,
        leadTime: leadTime,
        scareFilter: scareFilter,
        skippedWarnings: buildSkippedWarningCheck(),
      ),
    );
    warnings = BackgroundWarnings(
      playback: playback,
      scheduler: scheduler,
      appUse: appUse,
      now: wallClock.call,
    );
  }

  /// A playing rig that ticked once at [elapsed], then was left.
  static Future<OneWarnerRig> leftAt(Duration elapsed) async {
    final rig = OneWarnerRig()..playTo(elapsed);
    await rig.leave();
    return rig;
  }

  final Duration lead;
  final ValueNotifier<Movie?> selection;
  final ValueNotifier<Duration> leadTime;
  final ValueNotifier<ScareFilter> scareFilter;
  final clock = FakePlaybackClock();
  final wallClock = FakeWallClock();
  final alert = RecordingJumpScareAlert();
  final scheduler = RecordingBackgroundWarningScheduler();
  final appUse = FakeAppUse();
  late final PlaybackController playback;
  late final BackgroundWarnings warnings;

  /// Every scare time the app itself warned about, in order.
  List<Duration> get alerted =>
      alert.warned.map((scare) => scare.time).toList();

  /// The scare times whose notification is pending, at the current lead.
  List<Duration> get pending => [
    for (final time in scheduler.pending)
      time.difference(wallClock.current) + clock.elapsed + leadTime.value,
  ];

  /// When the warning for the scare at [scareTime] is due by the wall clock.
  DateTime dueTime(Duration scareTime) =>
      wallClock.current.add(scareTime - leadTime.value - clock.elapsed);

  /// Starts playback and ticks once at [elapsed].
  void playTo(Duration elapsed) {
    playback.start();
    tickAt(elapsed);
  }

  /// Both clocks run on to [elapsed], then playback ticks.
  void tickAt(Duration elapsed) {
    suspendUntil(elapsed);
    clock.emitTick();
  }

  void tickThrough(List<Duration> times) => times.forEach(tickAt);

  /// Both clocks run on to [elapsed] with no tick, as while suspended.
  void suspendUntil(Duration elapsed) {
    wallClock.advance(elapsed - clock.elapsed);
    clock.seekTo(elapsed);
  }

  /// Ends the app's use and waits for the scheduler's answer.
  Future<void> leave() async {
    appUse.leave();
    await pumpEventQueue();
  }
}
