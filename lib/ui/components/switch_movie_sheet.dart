import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/raised_surface.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// Asks before Watch Movie replaces the movie that is playing or paused: a
/// raised sheet floating just above the bottom edge.
///
/// It gets only the playing movie's title, never a movie or its scares, so
/// it can't spoil anything.
class SwitchMovieSheet extends StatelessWidget {
  const SwitchMovieSheet({required this.playingTitle, super.key});

  final String playingTitle;

  static const heading = 'Stop the current movie?';
  static const keepLabel = 'Keep current movie';
  static const switchLabel = 'Stop and watch this one';
  static const dismissLabel = 'Dismiss';

  static String body(String playingTitle) =>
      'Warnings for $playingTitle will stop, and this movie will start from '
      '0:00.';

  static final BorderRadius borderRadius = BorderRadius.circular(
    AppRadius.sheet,
  );

  /// True only when the user chose to switch. Tapping outside, swiping down
  /// or going back counts as keeping the current movie.
  static Future<bool> show(
    BuildContext context, {
    required String playingTitle,
  }) async {
    final choice = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      barrierLabel: dismissLabel,
      barrierColor: AppSurfaceColors.scrim,
      backgroundColor: AppSurfaceColors.sheetFill,
      sheetAnimationStyle: _animation(context),
      builder: (_) => SwitchMovieSheet(playingTitle: playingTitle),
    );
    return choice ?? false;
  }

  // The scrim fades with the route over the same duration. The leave curve is
  // flipped because a reversing animation runs its curve from 1 down to 0.
  static AnimationStyle _animation(BuildContext context) =>
      AppMotion.isReduced(context)
      ? AnimationStyle.noAnimation
      : AnimationStyle(
          duration: AppMotion.sheet,
          reverseDuration: AppMotion.sheet,
          curve: AppMotion.standard,
          reverseCurve: AppMotion.exit.flipped,
        );

  static const _edge = EdgeInsets.fromLTRB(
    AppSpacing.sheetEdge,
    0,
    AppSpacing.sheetEdge,
    AppSpacing.sheetEdge,
  );

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.sheetSide,
    AppSpacing.sheetTop,
    AppSpacing.sheetSide,
    AppSpacing.sheetBottom,
  );

  // The sheet floats over the home indicator area, as in the mockup; its
  // bottom padding keeps the buttons clear of the indicator.
  @override
  Widget build(BuildContext context) => Padding(
    padding: _edge,
    child: RaisedSurface(
      gradient: AppGradients.sheet,
      depth: AppElevation.sheet,
      borderRadius: borderRadius,
      child: SingleChildScrollView(padding: _padding, child: _content(context)),
    ),
  );

  Widget _content(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sheetGap,
    children: [
      _text(_heading(context)),
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sheetBodyBottom),
        child: _text(_body()),
      ),
      PrimaryActionButton(
        label: keepLabel,
        onPressed: () => _choose(context, switchMovie: false),
      ),
      SecondaryActionButton(
        label: switchLabel,
        onPressed: () => _choose(context, switchMovie: true),
      ),
    ],
  );

  static Widget _text(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sheetTextInset),
    child: child,
  );

  static Widget _heading(BuildContext context) => Semantics(
    header: true,
    child: Text(
      heading,
      style: AppTypography.sheetHeading.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );

  Widget _body() => Text(
    body(playingTitle),
    style: AppContentTypography.sheetBody.copyWith(
      color: AppSurfaceColors.sheetBody,
    ),
  );

  // Once the sheet has closed, a second tap in the same frame would
  // otherwise pop the screen under it.
  static void _choose(BuildContext context, {required bool switchMovie}) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).pop(switchMovie);
  }
}
