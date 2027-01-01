import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The timer's big countdown to the next jump scare, red once it's imminent.
/// Screen readers hear it in words, saying "major" under
/// [ScareFilter.majorOnly].
class ScareCountdownNumber extends StatelessWidget {
  const ScareCountdownNumber(
    this.countdown, {
    required this.scareFilter,
    super.key,
  });

  final ScareCountdown countdown;
  final ScareFilter scareFilter;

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
      label: PlaybackPhaseLabel.countdown(
        countdown.remaining,
        scareFilter: scareFilter,
      ),
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          // Keyed so that a new look shows at once instead of fading in.
          child: AnimatedDefaultTextStyle(
            key: ObjectKey(AppLook.of(context)),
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
