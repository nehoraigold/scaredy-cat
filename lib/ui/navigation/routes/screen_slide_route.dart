import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/edge_swipe_back.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The page route of every pushed screen: the screen fades in while sliding
/// from the end edge over [AppMotion.screenEnter], while the screen below
/// stays still, and leaves the same way back over [AppMotion.screenExit]. On
/// iOS it also follows the edge swipe back.
class ScreenSlideRoute<T> extends PageRoute<T> {
  ScreenSlideRoute({
    required this.builder,
    this.cutsIn = false,
    super.settings,
  });

  final WidgetBuilder builder;

  /// Shows the screen at once, for one the viewer didn't navigate to. It
  /// still slides out.
  final bool cutsIn;

  bool _slidesOut = true;

  /// Pops [context]'s route by fading only, for a screen that hands over to
  /// the one below it (Ready → timer). Plain [Navigator.pop] for other
  /// routes.
  static void popInPlace(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route is ScreenSlideRoute) route._slidesOut = false;
    Navigator.of(context).pop();
  }

  @override
  Duration get transitionDuration => cutsIn
      ? Duration.zero
      : AppMotion.duration(navigator!.context, AppMotion.screenEnter);

  @override
  Duration get reverseTransitionDuration => AppMotion.duration(
    navigator!.context,
    _slidesOut ? AppMotion.screenExit : AppMotion.fade,
  );

  // The controller reads the durations once, when the route is installed, so
  // they are read again here: a reduce-motion change since then applies to
  // the next push or pop.
  @override
  TickerFuture didPush() {
    controller?.duration = transitionDuration;
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }

  @override
  bool get opaque => true;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  // The secondary animation is ignored, so the screen below never moves.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => ScreenSlideTransition(
    animation: animation,
    isTracking: popGestureInProgress,
    slidesOut: _slidesOut,
    child: EdgeSwipeBack(route: this, child: child),
  );

  // TransitionRoute restarts a committed swipe's exit from fully shown, a
  // visible jump; this lets the pop carry on from where the finger left it.
  @override
  void handleCommitBackGesture() {
    final navigator = this.navigator;
    if (!isCurrent || navigator == null) {
      return super.handleCommitBackGesture();
    }
    navigator.pop();
    _stopGestureWhenSettled(navigator);
  }

  void _stopGestureWhenSettled(NavigatorState navigator) {
    final controller = this.controller;
    if (controller == null || !controller.isAnimating) {
      return navigator.didStopUserGesture();
    }
    late final AnimationStatusListener onStatus;
    onStatus = (_) {
      controller.removeStatusListener(onStatus);
      navigator.didStopUserGesture();
    };
    controller.addStatusListener(onStatus);
  }
}
