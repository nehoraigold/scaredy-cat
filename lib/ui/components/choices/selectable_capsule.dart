import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// A capsule as wide as its [label], after an optional [glyph], that fills
/// with the primary color while [isSelected]. It grows with large text.
///
/// It has no semantics of its own: its caller wraps it in a labeled
/// `Semantics` with the same [onTap].
class SelectableCapsule extends StatelessWidget {
  const SelectableCapsule({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.glyph,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final AppGlyph? glyph;

  static final _borderRadius = BorderRadius.circular(AppRadius.capsule);

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md + AppSizes.selectorEdge,
    vertical: AppSpacing.xs,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: isSelected ? 1 : 0),
        duration: AppMotion.duration(context, AppMotion.quick),
        curve: AppMotion.standard,
        builder: (_, selection, _) => _capsule(
          fill: _between(
            AppSurfaceColors.secondaryFill,
            colors.primary,
            selection,
          ),
          edge: _between(
            AppSurfaceColors.secondaryEdge,
            colors.primary,
            selection,
          ),
          ink: _between(colors.onSurface, colors.onPrimary, selection),
        ),
      ),
    );
  }

  static Color _between(Color plain, Color selected, double selection) =>
      Color.lerp(plain, selected, selection)!;

  // The tap target is inside the decoration, so its focus highlight shows
  // over the fill, and it covers the edge, so all of the height takes taps.
  Widget _capsule({
    required Color fill,
    required Color edge,
    required Color ink,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: Border.all(color: edge, width: AppSizes.selectorEdge),
      borderRadius: _borderRadius,
    ),
    child: SilentTapTarget(
      onTap: onTap,
      borderRadius: _borderRadius,
      builder: (_, isPressed) => PressedFill(
        isPressed: isPressed,
        color: AppSurfaceColors.secondaryPressed,
        borderRadius: _borderRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.choicePill),
          child: Padding(padding: _padding, child: _content(ink)),
        ),
      ),
    ),
  );

  Widget _content(Color ink) {
    final glyph = this.glyph;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        if (glyph != null)
          GlyphIcon(
            glyph,
            color: ink,
            size: const Size.square(AppSizes.choiceGlyph),
          ),
        Flexible(
          child: Text(
            label,
            style: AppContentTypography.selectorLabel.copyWith(color: ink),
          ),
        ),
      ],
    );
  }
}
