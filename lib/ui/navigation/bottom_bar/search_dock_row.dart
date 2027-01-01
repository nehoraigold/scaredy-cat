import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_fade.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/motion/inert_when.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_dock_geometry.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_transition.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_bar_builder.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The bottom bar's row at one moment of [transition]: the tab bar, the
/// search field, the round button, and the magnifying glass that moves between
/// the button and the field.
class SearchDockRow extends StatelessWidget {
  const SearchDockRow({
    required this.transition,
    required this.opening,
    required this.home,
    required this.tabBar,
    required this.onQueryChanged,
    super.key,
  });

  final SearchTransition transition;

  /// Counts the times search opened. Each one gets a field of its own, which
  /// starts empty and takes focus even if the last one is still leaving.
  final int opening;
  final HomeTab home;
  final TabBarBuilder tabBar;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.dock,
    child: LayoutBuilder(
      builder: (context, constraints) => Stack(
        clipBehavior: Clip.none,
        children: _parts(context, _geometry(context, constraints.maxWidth)),
      ),
    ),
  );

  SearchDockGeometry _geometry(BuildContext context, double width) =>
      SearchDockGeometry(
        width: width,
        glyphInset: MovieSearchField.glyphInsetIn(AppLook.of(context)),
        progress: transition.progress,
      );

  // The magnifying glass is last, so it stays above the glass it crosses.
  List<Widget> _parts(BuildContext context, SearchDockGeometry geometry) => [
    if (transition.hasClosedBars) _tabBar(geometry),
    if (transition.hasField) _field(geometry),
    _button(geometry),
    _magnifyingGlass(context, geometry),
  ];

  // Every part has a key, so none remounts as another comes or goes.
  static Widget _place(
    Object part, {
    required double start,
    required double width,
    required Widget child,
  }) => PositionedDirectional(
    key: ValueKey(part),
    start: start,
    width: width,
    height: AppSizes.dock,
    child: child,
  );

  Widget _tabBar(SearchDockGeometry geometry) => _place(
    _Part.tabBar,
    start: 0,
    width: geometry.tabBarWidth,
    child: GlassFade(
      opacity: transition.closedBarsOpacity,
      child: InertWhen(
        isInert: transition.isOpen,
        child: tabBar(contentWidth: geometry.restingWidth),
      ),
    ),
  );

  Widget _field(SearchDockGeometry geometry) => _place(
    (_Part.field, opening),
    start: geometry.fieldStart,
    width: geometry.fieldWidth,
    child: GlassFade(
      opacity: transition.fieldOpacity,
      child: InertWhen(
        isInert: !transition.isOpen,
        child: MovieSearchField(
          onChanged: onQueryChanged,
          contentWidth: geometry.restingWidth,
          textOpacity: transition.textOpacity,
        ),
      ),
    ),
  );

  Widget _button(SearchDockGeometry geometry) => _place(
    _Part.button,
    start: geometry.buttonStart,
    width: AppSizes.dock,
    child: MovieSearchButton(
      home: home,
      closeGlyphOpacity: transition.closeGlyphOpacity,
    ),
  );

  // Its painter would otherwise take the taps meant for the button.
  static Widget _magnifyingGlass(
    BuildContext context,
    SearchDockGeometry geometry,
  ) => _place(
    _Part.magnifyingGlass,
    start: geometry.glyphStart,
    width: AppSizes.dockIcon,
    child: IgnorePointer(
      child: Center(
        child: GlyphIcon(
          AppGlyph.search,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ),
  );
}

enum _Part { tabBar, field, button, magnifyingGlass }
