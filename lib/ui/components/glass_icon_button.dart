import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// A round glass button with one icon, as tall as the tab bar beside it.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  static final _round = BorderRadius.circular(AppRadius.capsule);

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    onTap: onPressed,
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: AppSizes.dock,
      child: GlassSurface(
        borderRadius: _round,
        onTap: onPressed,
        child: Center(
          child: Icon(
            icon,
            size: AppSizes.dockIcon,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ),
    ),
  );
}
