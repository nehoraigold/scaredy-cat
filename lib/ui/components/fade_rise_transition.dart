import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Content entering fades in while rising [AppMotion.rise]; content leaving
/// only fades, takes no taps and leaves semantics at once.
class FadeRiseTransition extends StatelessWidget {
  const FadeRiseTransition({
    required this.animation,
    required this.child,
    super.key,
  });

  /// Linear, 0 hidden to 1 at rest. Running in reverse means leaving.
  final Animation<double> animation;
  final Widget child;

  /// For [AnimatedSwitcher.transitionBuilder].
  static Widget builder(Widget child, Animation<double> animation) =>
      FadeRiseTransition(animation: animation, child: child);

  // The curves are applied here rather than through a CurvedAnimation, which
  // would add a listener to the caller's animation on every build. The tree
  // keeps one shape in both directions so the child keeps its state.
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (_, child) {
      final leaving = animation.status == AnimationStatus.reverse;
      return IgnorePointer(
        ignoring: leaving,
        child: ExcludeSemantics(
          excluding: leaving,
          child: Transform.translate(
            offset: leaving ? Offset.zero : Offset.zero.translate(0, _riseLeft),
            child: Opacity(
              opacity: leaving ? _leavingOpacity : _enteringOpacity,
              alwaysIncludeSemantics: true,
              child: child,
            ),
          ),
        ),
      );
    },
    child: child,
  );

  double get _enteringOpacity => AppMotion.standard.transform(animation.value);

  double get _riseLeft => (1 - _enteringOpacity) * AppMotion.rise;

  // Flipped, so the leave starts slow and speeds up as the value falls.
  double get _leavingOpacity =>
      AppMotion.exit.flipped.transform(animation.value);
}
