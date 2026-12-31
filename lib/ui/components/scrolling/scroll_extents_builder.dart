import 'package:material_ui/material_ui.dart';

/// Rebuilds [builder] around [child], a scroll view, with how much of its
/// content is hidden before and after the view, 0 at an edge that shows.
class ScrollExtentsBuilder extends StatefulWidget {
  const ScrollExtentsBuilder({
    required this.builder,
    required this.child,
    super.key,
  });

  final Widget Function(double before, double after, Widget child) builder;
  final Widget child;

  @override
  State<ScrollExtentsBuilder> createState() => _ScrollExtentsBuilderState();
}

class _ScrollExtentsBuilderState extends State<ScrollExtentsBuilder> {
  // Only what the builder adds rebuilds as the content scrolls, not the
  // content.
  final _hidden = ValueNotifier<({double before, double after})>((
    before: 0,
    after: 0,
  ));

  @override
  void dispose() {
    _hidden.dispose();
    super.dispose();
  }

  // Offsets come with scroll updates, sizes with metrics notifications
  // (the first layout, a tile expanding, a text size change).
  bool _track(Notification notification) {
    final metrics = switch (notification) {
      ScrollUpdateNotification(:final metrics, depth: 0) => metrics,
      ScrollMetricsNotification(:final metrics, depth: 0) => metrics,
      _ => null,
    };
    if (metrics != null) {
      _hidden.value = (
        before: metrics.extentBefore,
        after: metrics.extentAfter,
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _hidden,
    builder: (_, hidden, child) =>
        widget.builder(hidden.before, hidden.after, child!),
    child: NotificationListener(onNotification: _track, child: widget.child),
  );
}
