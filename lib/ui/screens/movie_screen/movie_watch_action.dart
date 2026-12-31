import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_hint_text.dart';

/// Watch Movie and the hint under it that says when to tap it.
class MovieWatchAction extends StatelessWidget {
  const MovieWatchAction({required this.onWatch, super.key});

  final VoidCallback onWatch;

  static const watchLabel = 'Watch Movie';
  static const watchHint =
      'Tap when the movie itself begins, after trailers and ads.';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PrimaryActionButton(
        label: watchLabel,
        glyph: AppGlyph.play,
        onPressed: onWatch,
      ),
      MovieHintText(
        watchHint,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ],
  );
}
