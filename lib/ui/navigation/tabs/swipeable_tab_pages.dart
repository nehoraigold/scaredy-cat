import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_page_stack.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_slide_controller.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_swipe_detector.dart';

/// The tab pages, which follow [slide]'s pages position and move it with a
/// sideways swipe.
class SwipeableTabPages extends StatefulWidget {
  const SwipeableTabPages({
    required this.pages,
    required this.slide,
    required this.canSwipe,
    super.key,
  });

  final List<Widget> pages;
  final TabSlideController slide;

  /// False while swiping is off, such as while searching.
  final bool canSwipe;

  @override
  State<SwipeableTabPages> createState() => _SwipeableTabPagesState();
}

class _SwipeableTabPagesState extends State<SwipeableTabPages> {
  @override
  void didUpdateWidget(SwipeableTabPages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.canSwipe) _letGo();
  }

  // The detector stops reporting once swiping is off, so a touch under way
  // would never end.
  void _letGo() => widget.slide
    ..cancelDrag()
    ..resume();

  @override
  Widget build(BuildContext context) => TabSwipeDetector(
    enabled: widget.canSwipe,
    onDown: widget.slide.hold,
    onStart: widget.slide.startDrag,
    onMove: widget.slide.dragBy,
    onRelease: widget.slide.release,
    onLost: widget.slide.resume,
    onSystemCancel: widget.slide.cancelDrag,
    child: AnimatedBuilder(
      animation: widget.slide.pagesPosition,
      builder: (_, _) => TabPageStack(
        pages: widget.pages,
        shown: widget.slide.pagesPosition.value,
      ),
    ),
  );
}
