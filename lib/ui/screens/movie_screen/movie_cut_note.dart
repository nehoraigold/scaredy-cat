import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_hint_text.dart';

/// Says which cut of the movie its jump scare data is about, because another
/// cut can shift the times. Only for a movie whose cut is known.
class MovieCutNote extends StatelessWidget {
  const MovieCutNote.scareTimes(this.cut, {super.key})
    : _prefix = scareTimesPrefix;

  const MovieCutNote.noJumpScares(this.cut, {super.key})
    : _prefix = noJumpScaresPrefix;

  static const scareTimesPrefix = 'Scare times match this cut: ';
  static const noJumpScaresPrefix = 'Checked for this cut: ';

  final String cut;
  final String _prefix;

  @override
  Widget build(BuildContext context) => MovieHintText(
    '$_prefix$cut',
    color: Theme.of(context).colorScheme.onSurface,
  );
}
