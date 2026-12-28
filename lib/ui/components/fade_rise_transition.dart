import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Content entering fades in while rising [AppMotion.rise]; content leaving
/// only fades, takes no taps and leaves semantics at once.
class FadeRiseTransition extends StatefulWidget {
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

  @override
  State<FadeRiseTransition> createState() => _FadeRiseTransitionState();
}

// Listens to the status as well as the value: a leave starts with the value
// unchanged, and the child must stop taking taps in that first frame.
class _FadeRiseTransitionState extends State<FadeRiseTransition> {
  bool get _isLeaving => widget.animation.status == AnimationStatus.reverse;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(FadeRiseTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation == widget.animation) return;
    oldWidget.animation.removeStatusListener(_onStatus);
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    super.dispose();
  }

  void _onStatus(AnimationStatus _) => setState(() {});

  // The tree keeps one shape in both directions so the child keeps its
  // state, and the child is passed through so frames don't rebuild it.
  @override
  Widget build(BuildContext context) {
    final leaving = _isLeaving;
    return IgnorePointer(
      ignoring: leaving,
      child: ExcludeSemantics(
        excluding: leaving,
        child: AnimatedBuilder(
          animation: widget.animation,
          builder: (_, child) => _frame(child!, leaving: leaving),
          child: widget.child,
        ),
      ),
    );
  }

  // The curves are applied here rather than through a CurvedAnimation, which
  // would add a listener to the caller's animation on every build. The leave
  // curve is flipped so it starts slow and speeds up as the value falls.
  Widget _frame(Widget child, {required bool leaving}) {
    final t = widget.animation.value;
    final opacity = leaving
        ? AppMotion.exit.flipped.transform(t)
        : AppMotion.standard.transform(t);
    final rise = leaving ? 0.0 : (1 - opacity) * AppMotion.rise;
    return Transform.translate(
      offset: Offset.zero.translate(0, rise),
      child: Opacity(
        opacity: opacity,
        alwaysIncludeSemantics: true,
        child: child,
      ),
    );
  }
}
