import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/formatting/text/loading_dots_cycle.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Rebuilds [builder] with how many loading dots to show, one step every
/// [AppMotion.dotStep]. Each step is a cut, not a fade.
///
/// Under reduce motion it holds every dot and stops ticking. Its ticker
/// follows [TickerMode], so it doesn't tick in an offstage tab.
class SteppingDots extends StatefulWidget {
  const SteppingDots({required this.builder, super.key});

  final Widget Function(BuildContext context, int visibleDots) builder;

  @override
  State<SteppingDots> createState() => _SteppingDotsState();
}

class _SteppingDotsState extends State<SteppingDots>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  int _step = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.isReduced(context)) {
      _ticker.stop();
      _step = 0;
    } else if (!_ticker.isActive) {
      _step = 0;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final step = elapsed.inMicroseconds ~/ AppMotion.dotStep.inMicroseconds;
    if (step != _step) setState(() => _step = step);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, LoadingDotsCycle.visibleAfter(_step));
}
