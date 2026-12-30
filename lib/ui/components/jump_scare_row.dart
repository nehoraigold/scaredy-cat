import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The visible row of a `JumpScareTile`: the type's glyph, the time if there
/// is one and the type label, then [trailing]. Decoration only: the tile
/// carries the button and its label.
class JumpScareRow extends StatelessWidget {
  const JumpScareRow({
    required this.style,
    required this.time,
    required this.trailing,
    super.key,
  });

  final JumpScareTypeStyle style;

  /// Null leaves the time out, and the type label takes on its look.
  final String? time;
  final Widget trailing;

  // Every row sits under a hairline, which the mockup's row height counts.
  static const double _minHeight = AppSizes.scareRowHeight - AppSizes.hairline;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.rowStart),
        child: Row(
          spacing: AppSpacing.scareRowGap,
          children: [
            GlyphIcon(
              style.glyph,
              color: style.color(colors),
              size: const Size.square(AppSizes.scareIcon),
            ),
            Expanded(child: _timeAndType(colors)),
            trailing,
          ],
        ),
      ),
    );
  }

  // A wrap, so at large text the type moves under the time instead of
  // squeezing either one.
  Widget _timeAndType(ColorScheme colors) {
    final time = this.time;
    final leading = AppContentTypography.scareTime.copyWith(
      color: colors.onSurface,
    );
    final secondary = AppContentTypography.scareType.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Wrap(
      spacing: AppSpacing.scareRowGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (time != null) Text(time, softWrap: false, style: leading),
        Text(style.label, style: time == null ? leading : secondary),
      ],
    );
  }
}
