import 'package:material_ui/material_ui.dart';

import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Motion tokens. Motion is short, quiet and never decorative: opacity and
/// small position shifts only, with no bounce, except where `docs/DESIGN.md`
/// says so. Widgets get every duration through [duration], so reduced motion
/// drops them all in one place.
abstract final class AppMotion {
  /// Content swaps, cards and bars appearing, and things leaving.
  static const Duration fade = Duration(milliseconds: 150);

  /// Pressed-state color and switches.
  static const Duration quick = Duration(milliseconds: 120);

  /// Tab position changes, expand and collapse.
  static const Duration move = Duration(milliseconds: 250);

  /// A pushed screen entering.
  static const Duration screenEnter = Duration(milliseconds: 350);

  /// A pushed screen leaving.
  static const Duration screenExit = Duration(milliseconds: 250);

  /// Modal sheet in and out.
  static const Duration sheet = Duration(milliseconds: 300);

  /// One step of the loading dots. With [refreshTurn], the app's only
  /// continuous motion, used only while waiting for the network.
  static const Duration dotStep = Duration(seconds: 1);

  /// One full turn of the pull-to-refresh arrow, and the shortest time the
  /// list stays pushed down while refreshing.
  static const Duration refreshTurn = Duration(seconds: 1);

  /// How long the failure notice at the top of Movies stays.
  static const Duration noticeDuration = Duration(seconds: 8);

  /// How long a press on the timer's dot lasts before it grabs the dot. It
  /// guards against accidents, so reduce motion keeps it.
  static const Duration dotHold = Duration(milliseconds: 200);

  /// Everything entering or moving.
  static const Curve standard = Curves.easeOutCubic;

  /// Things leaving.
  static const Curve exit = Curves.easeInCubic;

  /// The only translation distance in the app.
  static const double slideOffset = AppSpacing.lg;

  /// The rise of content that fades in.
  static const double rise = slideOffset / 3;

  // Android's "Remove animations" sets disableAnimations and iOS Reduce Motion
  // sets reduceMotion, so either one counts. Read from MediaQuery so an in-app
  // setting can override both once, at the root.
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.reduceMotionOf(context);

  /// [token], or [Duration.zero] when motion is reduced.
  static Duration duration(BuildContext context, Duration token) =>
      isReduced(context) ? Duration.zero : token;
}
