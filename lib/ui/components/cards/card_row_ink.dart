import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

/// Makes a row in a card one silent tap target: no sound, no haptic and no
/// splash, only the pressed fill over the row's whole box.
class CardRowInk extends StatelessWidget {
  const CardRowInk({required this.onTap, required this.child, super.key});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => SilentTapTarget(
    onTap: onTap,
    builder: (context, isPressed) => PressedFill(
      isPressed: isPressed,
      color: AppLook.of(context).surface.rowPressed,
      child: child,
    ),
  );
}
