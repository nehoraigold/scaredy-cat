import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// One jump scare as a row in the Movie card: its type and time, with the
/// description hidden until tapped so the list never spoils the movie.
///
/// [followsDivider] is true for every row under a hairline. The mockup's
/// rows are 62 tall counting that line, so these rows give it 1 dp back.
class JumpScareTile extends StatefulWidget {
  const JumpScareTile(this.jumpScare, {this.followsDivider = false, super.key});

  final JumpScare jumpScare;
  final bool followsDivider;

  static const collapsedGlyph = AppGlyph.expand;
  static const expandedGlyph = AppGlyph.collapse;

  @override
  State<JumpScareTile> createState() => _JumpScareTileState();
}

class _JumpScareTileState extends State<JumpScareTile> {
  bool _isExpanded = false;

  void _toggle() => setState(() => _isExpanded = !_isExpanded);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = JumpScareTypeStyle.of(widget.jumpScare.type);
    final time = formatDuration(widget.jumpScare.time);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One button node, so the glyphs are never read out.
        Semantics(
          button: true,
          expanded: _isExpanded,
          label: '$time, ${style.label}',
          onTap: _toggle,
          excludeSemantics: true,
          child: CardRowInk(onTap: _toggle, child: _row(colors, style, time)),
        ),
        _resizing(context, _isExpanded ? _description(colors) : null),
      ],
    );
  }

  // AnimatedSize asserts with a zero duration, so reduced motion skips it.
  static Widget _resizing(BuildContext context, Widget? child) {
    final content = child ?? const SizedBox.shrink();
    if (MediaQuery.disableAnimationsOf(context)) return content;
    return AnimatedSize(
      duration: AppMotion.move,
      curve: AppMotion.standard,
      alignment: AlignmentDirectional.topStart,
      child: content,
    );
  }

  Widget _row(ColorScheme colors, JumpScareTypeStyle style, String time) =>
      ConstrainedBox(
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
              Expanded(child: _timeAndType(colors, time, style.label)),
              _expandGlyph,
            ],
          ),
        ),
      );

  double get _minHeight => widget.followsDivider
      ? AppSizes.scareRowHeight - AppSizes.hairline
      : AppSizes.scareRowHeight;

  // A wrap, so at large text the type moves under the time instead of
  // squeezing either one.
  static Widget _timeAndType(ColorScheme colors, String time, String type) =>
      Wrap(
        spacing: AppSpacing.scareRowGap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            time,
            softWrap: false,
            style: AppContentTypography.scareTime.copyWith(
              color: colors.onSurface,
            ),
          ),
          Text(
            type,
            style: AppContentTypography.scareType.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      );

  Widget get _expandGlyph => GlyphIcon(
    _isExpanded ? JumpScareTile.expandedGlyph : JumpScareTile.collapsedGlyph,
    color: AppSurfaceColors.chevron,
    size: const Size.square(AppSizes.expandIcon),
  );

  static const _descriptionPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.rowStart + AppSizes.scareIcon + AppSpacing.scareRowGap,
    end: AppSpacing.rowStart,
    bottom: AppSpacing.rowStart,
  );

  Widget _description(ColorScheme colors) => Padding(
    padding: _descriptionPadding,
    child: Text(
      widget.jumpScare.description,
      style: AppContentTypography.rowDetail.copyWith(
        color: colors.onSurfaceVariant,
      ),
    ),
  );
}
