import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// A state swap that only fades: a [child] with a new key or type fades in
/// over [AppMotion.fade] while the old one fades out. A child with the same
/// key and type updates in place, as a cut.
class FadeSwitcher extends StatelessWidget {
  const FadeSwitcher({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.duration(context, AppMotion.fade),
    transitionBuilder: FadeRiseTransition.fadeBuilder,
    layoutBuilder: _layout,
    child: child,
  );

  // Passthrough gives each child the constraints it would get alone, so a
  // child at rest lays out exactly as it did without the switcher.
  static Widget _layout(Widget? current, List<Widget> previous) => Stack(
    alignment: Alignment.center,
    fit: StackFit.passthrough,
    children: [...previous, ?current],
  );
}
