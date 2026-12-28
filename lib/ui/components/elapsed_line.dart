import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';

/// The timer's "Elapsed 0:36:24" line: one line that scales down rather than
/// wraps, read by screen readers as one phrase.
class ElapsedLine extends StatelessWidget {
  const ElapsedLine(this.elapsed, {super.key});

  static const label = 'Elapsed';

  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const style = AppContentTypography.elapsed;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(
          text: '$label ',
          style: style.copyWith(color: colors.onSurfaceVariant),
          children: [
            TextSpan(
              text: formatDuration(elapsed),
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
