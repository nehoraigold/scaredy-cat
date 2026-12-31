import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/sheets/confirm_sheet.dart';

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

  static String body(String playingTitle) =>
      'Warnings for $playingTitle will stop, and this movie will start from '
      '0:00.';

  /// True only when the user chose to switch. Tapping outside, swiping down
  /// or going back counts as keeping the current movie.
  static Future<bool> show(
    BuildContext context, {
    required String playingTitle,
  }) => ConfirmSheet.show(
    context,
    sheet: SwitchMovieSheet(playingTitle: playingTitle),
  );

  @override
  Widget build(BuildContext context) => ConfirmSheet(
    heading: heading,
    body: body(playingTitle),
    keepLabel: keepLabel,
    confirmLabel: switchLabel,
  );
}
