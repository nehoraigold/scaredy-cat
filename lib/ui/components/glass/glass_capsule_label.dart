import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';

/// The one-line `capsuleLabel` text on a glass capsule, inside [padding]. It
/// scales down rather than grow past the room it is given.
class GlassCapsuleLabel extends StatelessWidget {
  const GlassCapsuleLabel(this.label, {required this.padding, super.key});

  final String label;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: AppContentTypography.capsuleLabel.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ),
  );
}
