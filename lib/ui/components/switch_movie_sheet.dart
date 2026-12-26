import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Asks before Watch Movie replaces the movie that is playing or paused.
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

  /// True only when the user chose to switch. Tapping outside, swiping down
  /// or going back counts as keeping the current movie.
  static Future<bool> show(
    BuildContext context, {
    required String playingTitle,
  }) async {
    final theme = Theme.of(context);
    final choice = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      barrierLabel: dismissLabel,
      backgroundColor: theme.colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => SwitchMovieSheet(playingTitle: playingTitle),
    );
    return choice ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(heading, style: textTheme.titleLarge),
          ),
          const SizedBox(height: AppSpacing.stackGap),
          Text(body(playingTitle), style: textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.stackGap),
          PrimaryActionButton(
            label: keepLabel,
            onPressed: () => _choose(context, switchMovie: false),
          ),
          const SizedBox(height: AppSpacing.stackGap),
          SecondaryActionButton(
            label: switchLabel,
            onPressed: () => _choose(context, switchMovie: true),
          ),
        ],
      ),
    );
  }

  // Once the sheet has closed, a second tap in the same frame would
  // otherwise pop the screen under it.
  static void _choose(BuildContext context, {required bool switchMovie}) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).pop(switchMovie);
  }
}
