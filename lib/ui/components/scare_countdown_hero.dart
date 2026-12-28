import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/formatting/describe_duration.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The timer's readout inside its ring: a label, the time to the next jump
/// scare or the finished check, and the elapsed time. Only the check has gaps
/// around it. It needs a bounded height: the number and the gaps give up
/// height first when space is short.
class ScareCountdownHero extends StatelessWidget {
  const ScareCountdownHero({
    required this.phase,
    required this.countdown,
    required this.elapsed,
    super.key,
  });

  final PlaybackPhase phase;

  /// Null when no jump scare is left.
  final ScareCountdown? countdown;

  final Duration elapsed;

  /// Flexible, so on a small ring or at large text it shrinks before the
  /// text or the check does.
  static const _finishedGap = Flexible(child: SizedBox(height: AppSpacing.md));

  @override
  Widget build(BuildContext context) {
    final countdown = this.countdown;
    final isFinished = phase == PlaybackPhase.finished;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FadeSwitcher(child: _HeroLabel(phase, key: _fadeGroupOf(phase))),
        if (isFinished) ...const [_finishedGap, _FinishedIcon(), _finishedGap],
        if (!isFinished && countdown != null)
          Flexible(child: _CountdownNumber(countdown)),
        ElapsedLine(elapsed),
      ],
    );
  }

  // Pause, resume and finishing cross-fade the label; the changes while
  // running, such as the red "Jump scare now", stay cuts.
  static ValueKey<PlaybackPhase> _fadeGroupOf(PlaybackPhase phase) =>
      ValueKey(switch (phase) {
        PlaybackPhase.paused || PlaybackPhase.finished => phase,
        _ => PlaybackPhase.counting,
      });
}

/// A live region, so a screen reader announces each new label once, when it
/// appears, instead of the number every second.
class _HeroLabel extends StatelessWidget {
  const _HeroLabel(this.phase, {super.key});

  final PlaybackPhase phase;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        PlaybackPhaseLabel.of(phase),
        textAlign: TextAlign.center,
        maxLines: 1,
        style: _style(Theme.of(context).colorScheme),
      ),
    ),
  );

  TextStyle _style(ColorScheme colors) {
    const style = AppContentTypography.timerLabel;
    if (phase != PlaybackPhase.imminent) {
      return style.copyWith(color: colors.onSurfaceVariant);
    }
    return style.copyWith(color: colors.error, fontWeight: FontWeight.w600);
  }
}

/// Decoration only: the live-region label above already says it.
class _FinishedIcon extends StatelessWidget {
  const _FinishedIcon();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: GlyphIcon(
      AppGlyph.checkCircle,
      color: Theme.of(context).colorScheme.secondary,
      size: const Size.square(AppSizes.statusIcon),
    ),
  );
}

class _CountdownNumber extends StatelessWidget {
  const _CountdownNumber(this.countdown);

  final ScareCountdown countdown;

  /// `h:mm:ss` is wider than `mm:ss`, so it gets the smaller size.
  TextStyle get _size => countdown.remaining.inHours > 0
      ? AppTypography.countdownLong
      : AppTypography.countdown;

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
            duration: AppMotion.duration(context, AppMotion.fade),
            style: theme.textTheme.displayLarge!
                .merge(_size)
                .copyWith(color: color),
            child: Text(formatCountdown(countdown.remaining)),
          ),
        ),
      ),
    );
  }
}
