import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

/// A circular arrow with the seconds of [offset] inside it, counterclockwise
/// for a negative one. The number scales down rather than touch the arrow.
/// Decoration only: the button around it carries the label.
class SkipArrow extends StatelessWidget {
  const SkipArrow(this.offset, {required this.color, super.key});

  final Duration offset;
  final Color color;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      GlyphIcon(
        offset.isNegative ? AppGlyph.skipBack : AppGlyph.skipForward,
        color: color,
        size: const Size.square(AppTimerLayout.skipGlyph),
      ),
      Positioned.fromRect(
        rect: AppTimerLayout.skipNumber,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${offset.inSeconds.abs()}',
            style: AppTimerTypography.skipAmount.copyWith(color: color),
          ),
        ),
      ),
    ],
  );
}
