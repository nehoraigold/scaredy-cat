import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/ui/components/glass/glass_fade.dart';
import 'package:scaredy_cat/ui/components/motion/inert_when.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_dock_row.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_transition.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_bar_builder.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The app's bottom bar: [nowPlaying] above the tab bar and the search button
/// while search is closed, and the search field and the same button, now
/// Close, while it is open. One progress value moves every part between the
/// two, so a change of mind turns it around where it is. System Back closes
/// search before it leaves the app.
class MovieSearchDock extends StatefulWidget {
  const MovieSearchDock({
    required this.home,
    required this.nowPlaying,
    required this.tabBar,
    super.key,
  });

  final HomeTab home;
  final Widget nowPlaying;
  final TabBarBuilder tabBar;

  @override
  State<MovieSearchDock> createState() => _MovieSearchDockState();
}

class _MovieSearchDockState extends State<MovieSearchDock>
    with SingleTickerProviderStateMixin {
  late MovieSearch _search;
  late bool _isOpen;
  late final AnimationController _progress;
  int _opening = 0;

  @override
  void initState() {
    super.initState();
    _isOpen = context.read<MovieSearch>().isOpen;
    _progress = AnimationController(vsync: this, value: _isOpen ? 1 : 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _search = context.watch<MovieSearch>();
    if (_search.isOpen == _isOpen) return;
    _isOpen = _search.isOpen;
    if (_isOpen) _opening++;
    _moveTo(_isOpen ? 1 : 0);
  }

  // One curve both ways, so turning around never jumps.
  void _moveTo(double target) => unawaited(
    _progress.animateTo(
      target,
      duration: AppMotion.duration(context, AppMotion.move),
      curve: AppMotion.standard,
    ),
  );

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isOpen,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _search.close();
    },
    child: AnimatedBuilder(
      animation: _progress,
      builder: (_, _) =>
          _bar(SearchTransition(_progress.value, isOpen: _isOpen)),
    ),
  );

  // The now-playing bar brings its own gap above it, and the open bar needs
  // one. It goes above everything, where adding it moves nothing. The keys
  // keep the row, and the focus in it, as the now-playing bar leaves.
  Widget _bar(SearchTransition transition) => Padding(
    padding: EdgeInsets.only(
      top: transition.isOpen ? AppSpacing.floatingBarGap : AppSpacing.none,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (transition.hasClosedBars)
          KeyedSubtree(
            key: const ValueKey(#nowPlaying),
            child: _nowPlaying(transition),
          ),
        KeyedSubtree(key: const ValueKey(#row), child: _row(transition)),
      ],
    ),
  );

  Widget _nowPlaying(SearchTransition transition) => GlassFade(
    opacity: transition.closedBarsOpacity,
    child: InertWhen(isInert: transition.isOpen, child: widget.nowPlaying),
  );

  Widget _row(SearchTransition transition) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.dockEdge),
    child: SearchDockRow(
      transition: transition,
      opening: _opening,
      home: widget.home,
      tabBar: widget.tabBar,
      onQueryChanged: _search.updateQuery,
    ),
  );
}
