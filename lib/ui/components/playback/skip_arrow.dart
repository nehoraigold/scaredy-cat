import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

/// A circular arrow with the seconds of [offset] inside it, counterclockwise
/// for a negative one. The number scales down rather than touch the arrow.
/// Decoration only: the button around it carries the label.
class SkipArrow extends StatelessWidget {
  /// On the timer.
  const SkipArrow(this.offset, {required this.color, super.key})
    : _glyph = AppTimerLayout.skipGlyph,
      _amountStyle = AppTimerTypography.skipAmount;

  /// Smaller, in the `StepPicker`, which picks the arrow's size.
  const SkipArrow.option(
    this.offset, {
    required this._glyph,
    required this.color,
    super.key,
  }) : _amountStyle = AppTimerTypography.skipOptionAmount;

  final Duration offset;
  final Color color;
  final double _glyph;
  final TextStyle _amountStyle;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      GlyphIcon(
        offset.isNegative ? AppGlyph.skipBack : AppGlyph.skipForward,
        color: color,
        size: Size.square(_glyph),
      ),
      Positioned.fromRect(
        rect: AppTimerLayout.skipNumberIn(_glyph),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${offset.inSeconds.abs()}',
            style: _amountStyle.copyWith(color: color),
          ),
        ),
      ),
    ],
  );
}
