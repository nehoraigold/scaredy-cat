import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Places a screen's bottom bar, as `Scaffold.bottomNavigationBar`, floating
/// above the bottom edge, with its glass blurs grouped into one backdrop.
class FloatingBottomBar extends StatelessWidget {
  const FloatingBottomBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => BackdropGroup(
    child: Padding(
      padding: EdgeInsets.only(bottom: _bottomInset(context)),
      child: child,
    ),
  );

  // Scaffold never lifts its bottom bar above the keyboard, so the bar does.
  // On iOS it overlaps the home indicator inset, as the system's bars do.
  static double _bottomInset(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboard > 0) return keyboard + AppSpacing.sm;
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final system = MediaQuery.paddingOf(context).bottom;
    final overlap = isIOS ? AppSpacing.iosHomeIndicatorOverlap : 0.0;
    return max(system - overlap, AppSpacing.floatingBarGap);
  }
}
