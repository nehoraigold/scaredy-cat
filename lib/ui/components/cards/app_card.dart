import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/surface_depth.dart';

/// The redesign's one card look: a raised violet gradient with rounded
/// corners that clips its [child].
class AppCard extends StatelessWidget {
  const AppCard({required this.child, super.key});

  static final BorderRadius borderRadius = BorderRadius.circular(
    AppRadius.raisedCard,
  );

  static Gradient gradientOf(BuildContext context) =>
      AppLook.of(context).gradients.card;

  static SurfaceDepth depthOf(BuildContext context) =>
      AppLook.of(context).elevation.card;

  final Widget child;

  @override
  Widget build(BuildContext context) => RaisedSurface(
    gradient: gradientOf(context),
    depth: depthOf(context),
    borderRadius: borderRadius,
    child: child,
  );
}
