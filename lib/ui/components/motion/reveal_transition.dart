import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Content that grows down from its top edge and fades in as [animation]
/// runs from 0 to 1, and shrinks and fades out as it runs back. Nothing is
/// in the tree while the animation is dismissed, so hidden content is never
/// read out or tapped.
class RevealTransition extends StatefulWidget {
  const RevealTransition({
    required this.animation,
    required this.child,
    super.key,
  });

  /// Linear, 0 hidden to 1 shown. Running in reverse means collapsing.
  final Animation<double> animation;
  final Widget child;

  @override
  State<RevealTransition> createState() => _RevealTransitionState();
}

// Listens to the status as well as the value: a collapse starts with the
// value unchanged, and the child must stop taking taps in that first frame.
class _RevealTransitionState extends State<RevealTransition> {
  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(RevealTransition oldWidget) {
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

  @override
  Widget build(BuildContext context) {
    final status = widget.animation.status;
    if (status.isDismissed) return const SizedBox.shrink();
    final collapsing = status == AnimationStatus.reverse;
    return IgnorePointer(
      ignoring: collapsing,
      child: ExcludeSemantics(
        excluding: collapsing,
        child: AnimatedBuilder(
          animation: widget.animation,
          builder: (_, child) => _frame(child!),
          child: widget.child,
        ),
      ),
    );
  }

  // The curve is applied here rather than through a CurvedAnimation, which
  // would add a listener to the caller's animation on every build.
  Widget _frame(Widget child) {
    final progress = AppMotion.standard.transform(widget.animation.value);
    return ClipRect(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: progress,
        child: Opacity(
          opacity: progress,
          alwaysIncludeSemantics: true,
          child: child,
        ),
      ),
    );
  }
}
