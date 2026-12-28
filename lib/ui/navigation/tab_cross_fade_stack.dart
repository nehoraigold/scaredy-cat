import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Every tab stays mounted. The selected one fades in and rises, the one
/// left fades out, and the rest sit offstage with their tickers off, so no
/// tab ever loses its state.
class TabCrossFadeStack extends StatefulWidget {
  const TabCrossFadeStack({
    required this.selectedIndex,
    required this.children,
    super.key,
  });

  final int selectedIndex;
  final List<Widget> children;

  @override
  State<TabCrossFadeStack> createState() => _TabCrossFadeStackState();
}

class _TabCrossFadeStackState extends State<TabCrossFadeStack>
    with TickerProviderStateMixin {
  var _visibilities = <AnimationController>[];

  @override
  void initState() {
    super.initState();
    _visibilities = _createVisibilities();
  }

  @override
  void didUpdateWidget(TabCrossFadeStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length) {
      _disposeVisibilities();
      _visibilities = _createVisibilities();
    } else if (oldWidget.selectedIndex != widget.selectedIndex) {
      _show(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _disposeVisibilities();
    super.dispose();
  }

  List<AnimationController> _createVisibilities() => [
    for (var index = 0; index < widget.children.length; index++)
      AnimationController(
        vsync: this,
        duration: AppMotion.fade,
        value: index == widget.selectedIndex ? 1 : 0,
      )..addStatusListener(_onStatus),
  ];

  void _disposeVisibilities() {
    for (final visibility in _visibilities) {
      visibility.dispose();
    }
  }

  // Each run starts from the current value, so a tap mid-fade retargets
  // instead of queueing. A zero duration under reduced motion is a cut.
  void _show(int selected) {
    final duration = AppMotion.duration(context, AppMotion.fade);
    for (var index = 0; index < _visibilities.length; index++) {
      final visibility = _visibilities[index]..duration = duration;
      if (index == selected) {
        unawaited(visibility.forward());
      } else if (!visibility.isDismissed) {
        unawaited(visibility.reverse());
      }
    }
  }

  // Only the ends change what is offstage, so frames in between skip it.
  void _onStatus(AnimationStatus status) {
    if (status.isDismissed || status.isCompleted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      for (var index = 0; index < widget.children.length; index++) _tab(index),
    ],
  );

  Widget _tab(int index) {
    final visibility = _visibilities[index];
    return Offstage(
      offstage: visibility.isDismissed,
      child: TickerMode(
        enabled: index == widget.selectedIndex,
        child: FadeRiseTransition(
          animation: visibility,
          child: widget.children[index],
        ),
      ),
    );
  }
}
