import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The visible row of a `JumpScareTile`: the type's glyph and label, the time
/// if there is one, then [trailing]. Decoration only: the tile carries the
/// button and its label.
class JumpScareRow extends StatelessWidget {
  const JumpScareRow({
    required this.style,
    required this.time,
    required this.trailing,
    super.key,
  });

  final JumpScareTypeStyle style;

  /// Null leaves the time out, and the type label looks the same.
  final String? time;
  final Widget trailing;

  // Every row sits under a hairline, which the mockup's row height counts.
  static const double _minHeight = AppSizes.scareRowHeight - AppSizes.hairline;

  // The vertical part shows only when large text outgrows the minimum height.
  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.rowStart,
    vertical: AppSpacing.sm,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minHeight),
      child: Padding(
        padding: _padding,
        child: Row(
          spacing: AppSpacing.scareRowGap,
          children: [
            GlyphIcon(
              style.glyph,
              color: style.color(colors),
              size: const Size.square(AppSizes.scareIcon),
            ),
            Expanded(child: _typeAndTime(colors)),
            trailing,
          ],
        ),
      ),
    );
  }

  // A wrap, so at large text the time moves under the type instead of
  // squeezing either one.
  Widget _typeAndTime(ColorScheme colors) {
    final time = this.time;
    final lead = AppContentTypography.scareLead.copyWith(
      color: colors.onSurface,
    );
    final meta = AppContentTypography.scareMeta.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Wrap(
      spacing: AppSpacing.scareRowGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(style.label, style: lead),
        if (time != null) Text(time, softWrap: false, style: meta),
      ],
    );
  }
}
