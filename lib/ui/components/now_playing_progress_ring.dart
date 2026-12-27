import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The now-playing bar's small ring showing how far the movie is.
///
/// Decoration only: the bar's own semantics label says what matters.
class NowPlayingProgressRing extends StatelessWidget {
  const NowPlayingProgressRing({required this.progress, super.key});

  /// From 0 to 1; anything outside is clamped.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: AppSizes.nowPlayingRing,
        child: CircularProgressIndicator(
          value: progress.clamp(0, 1).toDouble(),
          strokeWidth: AppSizes.nowPlayingRingStroke,
          color: scheme.secondary,
          backgroundColor: scheme.outline,
        ),
      ),
    );
  }
}
