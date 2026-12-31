import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';

/// Applies the in-app Reduce motion choice to everything below it by setting
/// the MediaQuery flags `AppMotion` reads. It sits in `MaterialApp.builder`,
/// above the root Navigator.
class ReduceMotionOverride extends StatelessWidget {
  const ReduceMotionOverride({required this.child, super.key});

  /// `MaterialApp.builder`'s child.
  final Widget? child;

  // Always one MediaQuery, whatever the choice: a conditional wrapper would
  // change the tree's shape and remount the Navigator, losing every route.
  @override
  Widget build(BuildContext context) {
    final choice = context.watch<ReduceMotionPreference>().choice;
    final platform = MediaQuery.of(context);
    return MediaQuery(
      data: choice == null
          ? platform
          : platform.copyWith(disableAnimations: choice, reduceMotion: choice),
      child: child ?? const SizedBox.shrink(),
    );
  }
}
