import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';

/// Fades between a movie's page and its timer. When the timer takes over, it
/// ignores touches for as long as a double tap can last, so the second tap of
/// one on Watch Movie never reaches Pause.
class TimerHandover extends StatefulWidget {
  const TimerHandover({
    required this.showsTimer,
    required this.child,
    super.key,
  });

  final bool showsTimer;
  final Widget child;

  @override
  State<TimerHandover> createState() => _TimerHandoverState();
}

class _TimerHandoverState extends State<TimerHandover> {
  Timer? _doubleTap;
  bool _ignoresTouches = false;

  @override
  void didUpdateWidget(TimerHandover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showsTimer && !oldWidget.showsTimer) _ignoreDoubleTap();
  }

  // Timed on its own rather than by the fade, which is shorter than a double
  // tap and instant with reduce motion.
  void _ignoreDoubleTap() {
    _ignoresTouches = true;
    _doubleTap?.cancel();
    _doubleTap = Timer(
      kDoubleTapTimeout,
      () => setState(() => _ignoresTouches = false),
    );
  }

  @override
  void dispose() {
    _doubleTap?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    absorbing: _ignoresTouches,
    child: FadeSwitcher(child: widget.child),
  );
}
