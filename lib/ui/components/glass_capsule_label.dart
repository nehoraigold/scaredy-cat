import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';

/// The one-line `adjustLabel` text on a glass capsule, inside [padding]. It
/// scales down rather than grow past the room it is given.
class GlassCapsuleLabel extends StatelessWidget {
  const GlassCapsuleLabel(
    this.label, {
    required this.padding,
    this.isEnabled = true,
    super.key,
  });

  final String label;
  final EdgeInsetsGeometry padding;

  /// False draws the label in the disabled color.
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: AppContentTypography.adjustLabel.copyWith(
            color: isEnabled ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
