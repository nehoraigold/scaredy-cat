import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

/// The small line of the timer's readout, such as "Elapsed 0:36:24": one line
/// that scales down rather than wraps, read by screen readers as one phrase.
class ReadoutLine extends StatelessWidget {
  const ReadoutLine(this.label, {this.value, this.color, super.key});

  final String label;

  /// Follows [label] and stands out from it.
  final String? value;

  /// Draws [label] in this color and bold. Null keeps it muted.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const style = AppTimerTypography.elapsed;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(
          text: value == null ? label : '$label ',
          style: style.copyWith(
            color: color ?? colors.onSurfaceVariant,
            fontWeight: color == null ? null : FontWeight.w600,
          ),
          children: [
            if (value case final value?)
              TextSpan(
                text: value,
                style: style.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}
