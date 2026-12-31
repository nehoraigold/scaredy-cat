import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bar_inset.dart';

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
  static double _bottomInset(BuildContext context) => FloatingBarInset.resolve(
    keyboard: MediaQuery.viewInsetsOf(context).bottom,
    systemBottom: MediaQuery.viewPaddingOf(context).bottom,
    isIOS: Theme.of(context).platform == TargetPlatform.iOS,
  );
}
