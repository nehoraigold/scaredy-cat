import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_line.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';

/// A movie's detail [lines] under its title: start-aligned muted text with
/// no gap between lines.
class MovieDetails extends StatelessWidget {
  const MovieDetails(this.lines, {super.key});

  final List<MovieDetailLine> lines;

  @override
  Widget build(BuildContext context) {
    final style = AppContentTypography.detailLine.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final line in lines) _line(line, style)],
    );
  }

  // One label per line, so the visible separator is never read out.
  Widget _line(MovieDetailLine line, TextStyle style) => Semantics(
    label: line.spoken,
    excludeSemantics: true,
    child: Text(line.visible, textAlign: TextAlign.start, style: style),
  );
}
