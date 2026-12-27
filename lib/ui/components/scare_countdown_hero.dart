import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/caps_text.dart';
import 'package:scaredy_cat/ui/formatting/describe_duration.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The timer's main visual: a label, and the time to the next jump scare or
/// the finished check.
class ScareCountdownHero extends StatelessWidget {
  const ScareCountdownHero({
    required this.phase,
    required this.countdown,
    super.key,
  });

  final PlaybackPhase phase;

  /// Null when no jump scare is left.
  final ScareCountdown? countdown;

  @override
  Widget build(BuildContext context) {
    final countdown = this.countdown;
    final isFinished = phase == PlaybackPhase.finished;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        _HeroLabel(PlaybackPhaseLabel.of(phase)),
        if (isFinished) const _FinishedIcon(),
        if (!isFinished && countdown != null) _CountdownNumber(countdown),
      ],
    );
  }
}

/// A live region, so a screen reader announces each new label once, when it
/// appears, instead of the number every second.
class _HeroLabel extends StatelessWidget {
  const _HeroLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: CapsText(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.label(Theme.of(context)),
    ),
  );
}

/// Decoration only: the live-region label above already says it.
class _FinishedIcon extends StatelessWidget {
  const _FinishedIcon();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      Icons.check_circle_outline_rounded,
      size: AppSizes.statusIcon,
      color: Theme.of(context).colorScheme.secondary,
    ),
  );
}

class _CountdownNumber extends StatelessWidget {
  const _CountdownNumber(this.countdown);

  final ScareCountdown countdown;

  // Shrinking the number on a narrow screen or at large text beats clipping.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = countdown.isImminent
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;
    return Semantics(
      label: '${describeDuration(countdown.remaining)} to the next warning',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedDefaultTextStyle(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.fade,
            style: theme.textTheme.displayLarge!
                .merge(AppTypography.countdown)
                .copyWith(color: color),
            child: Text(formatCountdown(countdown.remaining)),
          ),
        ),
      ),
    );
  }
}
