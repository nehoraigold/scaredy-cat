import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// Makes a row in a card one silent tap target: no sound, no haptic and no
/// splash, only the pressed fill over the row's whole box.
class CardRowInk extends StatelessWidget {
  const CardRowInk({required this.onTap, required this.child, super.key});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      enableFeedback: false,
      splashFactory: NoSplash.splashFactory,
      highlightColor: AppSurfaceColors.rowPressed,
      child: child,
    ),
  );
}
