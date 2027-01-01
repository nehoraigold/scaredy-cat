import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The round play/pause toggle: a raised violet circle with a white glyph.
/// It draws what [isPlaying] says and keeps no state of its own, so the
/// screen's state holder stays the only truth.
class PlaybackControl extends StatelessWidget {
  const PlaybackControl({
    required this.isPlaying,
    required this.onPressed,
    super.key,
  });

  static const playLabel = 'Play movie';
  static const pauseLabel = 'Pause movie';

  static final _round = BorderRadius.circular(AppRadius.capsule);

  final bool isPlaying;

  /// Null renders the control disabled.
  final VoidCallback? onPressed;

  // The button's own fill is clear, so its press overlay paints over the
  // raised surface's gradient, as on `PrimaryActionButton`.
  @override
  Widget build(BuildContext context) => RaisedSurface(
    gradient: AppGradients.primaryButton,
    depth: AppElevation.button,
    borderRadius: _round,
    child: SizedBox.square(
      dimension: AppTimerLayout.playbackControl,
      child: IconButton.filled(
        onPressed: onPressed,
        tooltip: isPlaying ? pauseLabel : playLabel,
        iconSize: AppTimerLayout.playbackControlIcon,
        style: IconButton.styleFrom(
          shape: const CircleBorder(),
          backgroundColor: AppSurfaceColors.raisedButtonFill,
        ),
        icon: FadeSwitcher(child: _glyph(context)),
      ),
    ),
  );

  // Keyed by the glyph, so play ⇄ pause cross-fades while the tooltip and
  // semantics switch at once.
  Widget _glyph(BuildContext context) {
    final glyph = isPlaying ? AppGlyph.pause : AppGlyph.play;
    return GlyphIcon(
      glyph,
      key: ValueKey(glyph),
      color: Theme.of(context).colorScheme.onPrimary,
      size: const Size.square(AppTimerLayout.playbackControlIcon),
    );
  }
}
