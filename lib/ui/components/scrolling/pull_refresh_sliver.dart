import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_indicator.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_labels.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_phase.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_space.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The pull to refresh at the top of a scroll view: arms past
/// [AppSizes.refreshTrigger], runs [onRefresh] on release, holds the list
/// down for at least [AppMotion.refreshTurn], then slides it back. It never
/// vibrates or plays a sound: in this app a vibration means a scare.
class PullRefreshSliver extends StatefulWidget {
  const PullRefreshSliver({
    required this.onRefresh,
    required this.labels,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final PullRefreshLabels labels;

  @override
  State<PullRefreshSliver> createState() => _PullRefreshSliverState();
}

class _PullRefreshSliverState extends State<PullRefreshSliver>
    with SingleTickerProviderStateMixin {
  late final _hold = AnimationController(vsync: this);
  PullRefreshPhase _phase = PullRefreshPhase.idle;
  bool _isRefreshing = false;
  Timer? _minimumHold;

  @override
  void dispose() {
    _minimumHold?.cancel();
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _hold,
    builder: (context, child) => PullRefreshSpace(
      holdExtent: _hold.value * AppSizes.refreshHold,
      child: child,
    ),
    child: LayoutBuilder(
      builder: (context, constraints) => _indicator(constraints.maxHeight),
    ),
  );

  Widget _indicator(double extent) {
    _advance(extent);
    if (extent <= 0) return const SizedBox.shrink();
    return SizedBox(
      height: extent,
      width: double.infinity,
      child: Center(
        child: PullRefreshIndicator(
          phase: _phase,
          progress: extent / AppSizes.refreshTrigger,
          labels: widget.labels,
        ),
      ),
    );
  }

  // Runs during layout, so anything that rebuilds waits for the frame's end.
  void _advance(double extent) {
    final previous = _phase;
    _phase = previous.next(extent: extent, isRefreshing: _isRefreshing);
    if (_phase == previous) return;
    if (_phase == PullRefreshPhase.armed) _afterFrame(() => _hold.value = 1);
    if (_phase == PullRefreshPhase.refreshing) {
      _isRefreshing = true;
      _afterFrame(_refresh);
    }
  }

  void _afterFrame(VoidCallback callback) =>
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) callback();
      });

  Future<void> _refresh() async {
    final minimumHold = Completer<void>();
    _minimumHold = Timer(AppMotion.refreshTurn, minimumHold.complete);
    await Future.wait([widget.onRefresh(), minimumHold.future]);
    if (!mounted) return;
    _isRefreshing = false;
    unawaited(
      _hold.animateTo(
        0,
        duration: AppMotion.duration(context, AppMotion.move),
        curve: AppMotion.standard,
      ),
    );
  }
}
