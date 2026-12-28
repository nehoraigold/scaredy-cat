import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_capsule_label.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// A plain glass capsule with a one-line [label] that scales down rather
/// than grow past [constraints]. Screen readers hear only [semanticsLabel].
class GlassCapsuleButton extends StatelessWidget {
  const GlassCapsuleButton({
    required this.label,
    required this.semanticsLabel,
    required this.onPressed,
    required this.constraints,
    required this.labelPadding,
    super.key,
  });

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  final String label;
  final String semanticsLabel;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;
  final BoxConstraints constraints;
  final EdgeInsets labelPadding;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: semanticsLabel,
    onTap: onPressed,
    excludeSemantics: true,
    child: GlassSurface(
      borderRadius: _capsule,
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: constraints,
        child: Center(
          child: GlassCapsuleLabel(
            label,
            padding: labelPadding,
            isEnabled: onPressed != null,
          ),
        ),
      ),
    ),
  );
}
