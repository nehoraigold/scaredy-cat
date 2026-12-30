import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

/// What the timer reveals about the next jump scare, under its ring: how
/// strong it is, as an icon, and its description. A part that [visibility]
/// hides is never built, so screen readers can't reach it either.
class NextScareDetails extends StatelessWidget {
  const NextScareDetails(this.jumpScare, {required this.visibility, super.key});

  final JumpScare jumpScare;
  final TimerVisibility visibility;

  static const _style = AppTimerTypography.scareDescription;

  /// The room to keep under the ring, whatever the next scare is, so the
  /// ring doesn't move from one scare to the next.
  static double reservedHeight(
    TimerVisibility visibility,
    TextScaler textScaler,
  ) {
    final icon = visibility.showsIntensity
        ? AppSpacing.md + AppSizes.timerScareIcon
        : 0.0;
    if (!visibility.showsDescription) return icon;
    return icon +
        _descriptionGap(visibility) +
        AppSizes.scareDescriptionLines * _lineHeight(textScaler);
  }

  static double _descriptionGap(TimerVisibility visibility) =>
      visibility.showsIntensity ? AppSpacing.sm : AppSpacing.md;

  // Rounded as Flutter rounds the lines it paints: at 2x text a fraction less
  // would make the space around the ring scroll by a hair.
  static double _lineHeight(TextScaler textScaler) =>
      (textScaler.scale(_style.fontSize!) * _style.height!).roundToDouble();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (visibility.showsIntensity) ...[
        const SizedBox(height: AppSpacing.md),
        SizedBox.square(
          dimension: AppSizes.timerScareIcon,
          child: _icon(Theme.of(context).colorScheme),
        ),
      ],
      if (visibility.showsDescription &&
          jumpScare.description.trim().isNotEmpty) ...[
        SizedBox(height: _descriptionGap(visibility)),
        Text(
          jumpScare.description,
          textAlign: TextAlign.center,
          style: _style.copyWith(color: AppSurfaceColors.scareDescription),
        ),
      ],
    ],
  );

  /// Null for a type whose glyph says nothing without its word.
  Widget? _icon(ColorScheme colors) {
    final style = JumpScareTypeStyle.of(jumpScare.type);
    final label = style.standaloneLabel;
    if (label == null) return null;
    return Semantics(
      label: label,
      child: GlyphIcon(
        style.glyph,
        color: style.color(colors),
        size: const Size.square(AppSizes.timerScareIcon),
      ),
    );
  }
}
