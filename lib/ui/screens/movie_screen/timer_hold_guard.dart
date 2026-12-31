import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';

/// Ignores every new touch on [child] while the viewer drags the time. Back
/// only cancels the drag then.
class TimerHoldGuard extends StatelessWidget {
  const TimerHoldGuard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isHeld = context.select(
      (PlaybackDragController drags) => drags.drag != null,
    );
    return PopScope(
      canPop: !isHeld,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.read<PlaybackDragController>().cancel();
      },
      child: AbsorbPointer(absorbing: isHeld, child: child),
    );
  }
}
