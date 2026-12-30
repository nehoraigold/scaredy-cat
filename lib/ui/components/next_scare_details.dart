import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

/// What the timer reveals about the next jump scare, under its ring: how
/// strong it is, as an icon and its word, and its description. A part that
/// [visibility] hides is never built, so screen readers can't reach it
/// either.
class NextScareDetails extends StatelessWidget {
  const NextScareDetails(this.jumpScare, {required this.visibility, super.key});

  final JumpScare jumpScare;
  final TimerVisibility visibility;

  @override
  Widget build(BuildContext context) {
    final spokenType = JumpScareTypeStyle.of(jumpScare.type).spokenLabel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        if (visibility.showsIntensity && spokenType != null)
          Semantics(
            label: spokenType,
            excludeSemantics: true,
            child: _type(Theme.of(context).colorScheme),
          ),
        if (visibility.showsDescription &&
            jumpScare.description.trim().isNotEmpty)
          _description(),
      ],
    );
  }

  Widget _type(ColorScheme colors) {
    final style = JumpScareTypeStyle.of(jumpScare.type);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        GlyphIcon(
          style.glyph,
          color: style.color(colors),
          size: const Size.square(AppSizes.timerScareIcon),
        ),
        Text(
          style.label,
          style: AppContentTypography.scareTime.copyWith(
            color: colors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _description() => Text(
    jumpScare.description,
    textAlign: TextAlign.center,
    style: AppTimerTypography.scareDescription.copyWith(
      color: AppSurfaceColors.scareDescription,
    ),
  );
}
