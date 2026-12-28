import 'package:material_ui/material_ui.dart';

/// One part of a header that two routes share across a push: a single copy
/// draws on top, still and opaque, while the rest of the incoming screen
/// slides and fades.
class SharedHeaderHero extends StatelessWidget {
  const SharedHeaderHero({required this.tag, required this.child, super.key});

  /// Pairs this part with the one on the other route that has the same tag.
  final Object tag;

  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: tag,
    transitionOnUserGestures: true,
    createRectTween: _verticalOnly,
    flightShuttleBuilder: _shuttle,
    child: child,
  );

  // The flight measures the incoming copy inside its route's sideways slide
  // on every frame. Screen transitions only move sideways and both headers
  // rest at the same x, so keeping the start x stops the shuttle following
  // the slide.
  static RectTween _verticalOnly(Rect? begin, Rect? end) {
    if (begin == null || end == null) return RectTween(begin: begin, end: end);
    return RectTween(
      begin: begin,
      end: end.shift(Offset(begin.left - end.left, 0)),
    );
  }

  // The shuttle draws in the navigator's overlay, above any Material, so it
  // takes the destination's themes along to keep the title's text style.
  // Only themes below the overlay need capturing: the shuttle inherits the
  // rest.
  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) => InheritedTheme.captureAll(
    toHeroContext,
    (toHeroContext.widget as Hero).child,
    to: Overlay.of(flightContext).context,
  );
}
