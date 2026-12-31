import 'package:material_ui/material_ui.dart';

/// Lays what [overlay] builds over [child], a scroll view. [overlay] gets how
/// much of the content is still below the view, 0 once its end shows.
class ContentBelowBuilder extends StatefulWidget {
  const ContentBelowBuilder({
    required this.overlay,
    required this.child,
    super.key,
  });

  final Widget Function(double contentBelow) overlay;
  final Widget child;

  @override
  State<ContentBelowBuilder> createState() => _ContentBelowBuilderState();
}

class _ContentBelowBuilderState extends State<ContentBelowBuilder> {
  // Only the overlay rebuilds as the content scrolls, not the content.
  final _contentBelow = ValueNotifier<double>(0);

  @override
  void dispose() {
    _contentBelow.dispose();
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
    if (metrics != null) _contentBelow.value = metrics.extentAfter;
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      NotificationListener(onNotification: _track, child: widget.child),
      ValueListenableBuilder(
        valueListenable: _contentBelow,
        builder: (_, contentBelow, _) => widget.overlay(contentBelow),
      ),
    ],
  );
}
