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
    flightShuttleBuilder: _shuttle,
    child: child,
  );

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
