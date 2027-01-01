import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';

/// The round glass button at the end of the bottom bar. While search is
/// closed it opens search on [home], selecting it first if another tab is
/// showing; while search is open it closes it.
///
/// It draws only the Close glyph: the magnifying glass moves between the
/// button and the field, so `SearchDockRow` draws it.
class MovieSearchButton extends StatelessWidget {
  const MovieSearchButton({
    required this.home,
    required this.closeGlyphOpacity,
    super.key,
  });

  static const closeLabel = 'Close search';

  final HomeTab home;
  final double closeGlyphOpacity;

  // What a tap does is settled here, not when it lands, so two taps in one
  // frame act once.
  @override
  Widget build(BuildContext context) {
    final search = context.watch<MovieSearch>();
    final isOpen = search.isOpen;
    return GlassIconButton(
      glyph: AppGlyph.close,
      glyphOpacity: closeGlyphOpacity,
      semanticLabel: isOpen ? closeLabel : MovieSearchField.hint,
      semanticHint: isOpen || home.isSelected
          ? null
          : 'Opens the ${home.label} tab',
      onPressed: isOpen ? search.close : () => _open(search),
    );
  }

  // Selecting before opening lands both in one frame, so the pages and the
  // bar move together.
  void _open(MovieSearch search) {
    home.select();
    search.open();
  }
}
