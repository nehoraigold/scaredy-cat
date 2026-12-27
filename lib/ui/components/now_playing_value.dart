import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The now-playing bar's trailing value: the time to the next jump scare, a
/// pause icon, a finished check, or nothing once no warning is left.
///
/// Decoration only: the bar's own semantics label says all of it.
class NowPlayingValue extends StatelessWidget {
  const NowPlayingValue({
    required this.phase,
    required this.countdown,
    super.key,
  });

  final PlaybackPhase phase;

  /// Null when no jump scare is left.
  final ScareCountdown? countdown;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final countdown = this.countdown;
    return switch (phase) {
      PlaybackPhase.paused => Icon(
        Icons.pause_rounded,
        color: scheme.onSurface,
      ),
      PlaybackPhase.finished => Icon(
        Icons.check_circle_outline_rounded,
        color: scheme.secondary,
      ),
      PlaybackPhase.counting ||
      PlaybackPhase.imminent when countdown != null => _time(countdown, scheme),
      _ => const SizedBox.shrink(),
    };
  }

  // Already large, so it stops growing at the large-text scale and leaves
  // the title room on a narrow phone.
  Widget _time(ScareCountdown countdown, ColorScheme scheme) =>
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: AppTypography.largeTextScale,
        child: Text(
          formatCountdown(countdown.remaining),
          style: AppTypography.countdownCompact.copyWith(
            color: phase == PlaybackPhase.imminent
                ? scheme.error
                : scheme.onSurface,
          ),
        ),
      );
}
