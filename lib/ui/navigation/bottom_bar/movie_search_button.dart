import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';

/// The round glass button beside the tab bar on every tab. It opens search
/// on [home], selecting it first if another tab is showing.
class MovieSearchButton extends StatelessWidget {
  const MovieSearchButton({required this.home, super.key});

  final HomeTab home;

  @override
  Widget build(BuildContext context) => GlassIconButton(
    glyph: AppGlyph.search,
    semanticLabel: MovieSearchField.hint,
    semanticHint: home.isSelected ? null : 'Opens the ${home.label} tab',
    onPressed: () => _open(context),
  );

  // Selecting before opening lands both in one frame, so no frame shows
  // home with the tab bar.
  void _open(BuildContext context) {
    home.select();
    context.read<MovieSearch>().open();
  }
}
