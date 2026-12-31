import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

/// Paints a screen's background gradient behind its content. Wrap it around
/// the screen's `SafeArea`, so the gradient reaches under the status bar.
class ScreenBackground extends StatelessWidget {
  const ScreenBackground({
    required this.child,
    this.gradient = AppGradients.background,
    super.key,
  });

  final Widget child;
  final Gradient gradient;

  // Ink (a ListTile's fill, press highlights) paints on the nearest Material.
  // Without this transparent one it would be the Scaffold's, under the
  // gradient, and the ink would be hidden.
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(gradient: gradient),
    child: Material(type: MaterialType.transparency, child: child),
  );
}
