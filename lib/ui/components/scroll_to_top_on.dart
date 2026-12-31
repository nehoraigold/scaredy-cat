import 'package:material_ui/material_ui.dart';

/// Jumps the scroll view around it to the top each time [listenable]
/// notifies. It must stay mounted while scrolled away, so wrap a child of a
/// `SliverToBoxAdapter`, not a lazy row.
///
/// It needs no `ScrollController`, which would take the scroll view off the
/// `PrimaryScrollController` and stop iOS's status bar tap from scrolling it.
class ScrollToTopOn extends StatefulWidget {
  const ScrollToTopOn({
    required this.listenable,
    required this.child,
    super.key,
  });

  final Listenable listenable;
  final Widget child;

  @override
  State<ScrollToTopOn> createState() => _ScrollToTopOnState();
}

class _ScrollToTopOnState extends State<ScrollToTopOn> {
  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_scrollToTop);
  }

  @override
  void didUpdateWidget(ScrollToTopOn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable == widget.listenable) return;
    oldWidget.listenable.removeListener(_scrollToTop);
    widget.listenable.addListener(_scrollToTop);
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_scrollToTop);
    super.dispose();
  }

  void _scrollToTop() {
    final position = Scrollable.of(context).position;
    position.jumpTo(position.minScrollExtent);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
