import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';

/// The round glass button beside the tab bar on Movies that opens search.
class MovieSearchButton extends StatelessWidget {
  const MovieSearchButton({super.key});

  @override
  Widget build(BuildContext context) => GlassIconButton(
    glyph: AppGlyph.search,
    semanticLabel: MovieSearchField.hint,
    onPressed: context.read<MovieSearch>().open,
  );
}
