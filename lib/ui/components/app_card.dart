import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/raised_surface.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// The redesign's one card look: a raised violet gradient with rounded
/// corners that clips its [child].
class AppCard extends StatelessWidget {
  const AppCard({required this.child, super.key});

  static final BorderRadius borderRadius = BorderRadius.circular(
    AppRadius.raisedCard,
  );

  final Widget child;

  @override
  Widget build(BuildContext context) => RaisedSurface(
    gradient: AppGradients.card,
    depth: AppElevation.card,
    borderRadius: borderRadius,
    child: child,
  );
}
