import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/timer_reading.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/timer/readout_line.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The timer's readout inside its ring while the viewer drags the time: the
/// dragged time in big digits and, when [showsNextScare], the time from there
/// to the next jump scare. Screen readers aren't told about any of its
/// changes. It needs a bounded height: the digits give up height first.
class DraggedTimeReadout extends StatelessWidget {
  const DraggedTimeReadout(
    this.reading, {
    required this.showsNextScare,
    required this.scareFilter,
    super.key,
  });

  static const finishLabel = 'Release to finish';

  final TimerReading reading;
  final bool showsNextScare;

  /// Which scares the countdown runs to, so its line can say so.
  final ScareFilter scareFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _scaledDown(
          reading.isMovieOver ? finishLabel : ElapsedLine.label,
          AppTimerTypography.timerLabel.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Flexible(
          child: _scaledDown(
            formatDuration(reading.elapsed),
            theme.textTheme.displayLarge!
                .merge(AppTypography.countdownLong)
                .copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
        if (showsNextScare && !reading.isMovieOver)
          _nextScare(theme.colorScheme),
      ],
    );
  }

  static Widget _scaledDown(String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, style: style),
  );

  // As if playing, because a paused timer's label would say "Paused" here.
  Widget _nextScare(ColorScheme colors) {
    final countdown = reading.countdown;
    final phase = PlaybackPhase.of(PlaybackStatus.playing, countdown);
    final isImminent = phase == PlaybackPhase.imminent;
    return ReadoutLine(
      PlaybackPhaseLabel.of(phase, scareFilter: scareFilter),
      value: countdown == null || isImminent
          ? null
          : formatCountdown(countdown.remaining),
      color: isImminent ? colors.error : null,
    );
  }
}
