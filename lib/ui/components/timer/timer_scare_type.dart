import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// How strong the next jump scare is, inside the timer ring: its icon and
/// its word. They scale down to fit [AppTimerLayout.typeBox] at large text.
/// An unknown type says nothing about the scare, so it builds nothing.
class TimerScareType extends StatelessWidget {
  const TimerScareType(this.type, {super.key});

  final JumpScareType type;

  @override
  Widget build(BuildContext context) {
    final style = JumpScareTypeStyle.of(type);
    final spokenLabel = style.spokenLabel;
    if (spokenLabel == null) return const SizedBox.shrink();
    return Semantics(
      label: spokenLabel,
      excludeSemantics: true,
      child: SizedBox.fromSize(
        size: AppTimerLayout.typeBox,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _iconAndWord(style, Theme.of(context).colorScheme),
        ),
      ),
    );
  }

  Widget _iconAndWord(JumpScareTypeStyle style, ColorScheme colors) => Row(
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
        style: AppContentTypography.scareLead.copyWith(color: colors.onSurface),
      ),
    ],
  );
}
