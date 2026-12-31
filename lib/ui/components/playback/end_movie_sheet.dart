import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/sheets/confirm_sheet.dart';

/// Asks before End stops the movie that is playing or paused.
///
/// It gets only the movie's title, never the movie or its scares, so it
/// can't spoil anything.
class EndMovieSheet extends StatelessWidget {
  const EndMovieSheet({required this.title, super.key});

  final String title;

  static const heading = 'End this movie?';
  static const keepLabel = 'Keep watching';
  static const endLabel = 'End movie';

  static String body(String title) =>
      'Warnings for $title will stop, and the timer will reset.';

  /// True only when the viewer chose to end. Tapping outside, swiping down
  /// or going back counts as keeping on watching.
  static Future<bool> show(BuildContext context, {required String title}) =>
      ConfirmSheet.show(context, sheet: EndMovieSheet(title: title));

  @override
  Widget build(BuildContext context) => ConfirmSheet(
    heading: heading,
    body: body(title),
    keepLabel: keepLabel,
    confirmLabel: endLabel,
  );
}
