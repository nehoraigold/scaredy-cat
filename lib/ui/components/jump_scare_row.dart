import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The visible row of a `JumpScareTile`: the type's glyph, the time and the
/// type label, then [trailing]. Decoration only: the tile carries the
/// button and its label.
class JumpScareRow extends StatelessWidget {
  const JumpScareRow({
    required this.style,
    required this.time,
    required this.trailing,
    this.followsDivider = false,
    super.key,
  });

  final JumpScareTypeStyle style;
  final String time;
  final Widget trailing;

  /// See `JumpScareTile.followsDivider`.
  final bool followsDivider;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: _minHeight),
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

  double get _minHeight => followsDivider
      ? AppSizes.scareRowHeight - AppSizes.hairline
      : AppSizes.scareRowHeight;

  // A wrap, so at large text the type moves under the time instead of
  // squeezing either one.
  Widget _timeAndType(ColorScheme colors) => Wrap(
    spacing: AppSpacing.scareRowGap,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        time,
        softWrap: false,
        style: AppContentTypography.scareTime.copyWith(color: colors.onSurface),
      ),
      Text(
        style.label,
        style: AppContentTypography.scareType.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
