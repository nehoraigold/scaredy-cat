import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/keyboard_visibility.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';
import 'package:scaredy_cat/ui/navigation/tabs/swipeable_tab_pages.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_bar_builder.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_slide_controller.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The root page: the selected tab's screen, scrolling behind a floating
/// bottom bar over a dark fade. A tab tap or a sideways swipe slides between
/// tabs.
///
/// Every tab stays mounted, so moving between tabs never loses a tab's state.
class AppShell extends StatefulWidget {
  const AppShell({
    required this.destinations,
    this.bottomBar = _tabBarAlone,
    this.canSwipe = _always,
    super.key,
  });

  final List<AppDestination> destinations;

  /// Builds the whole bottom bar, on every tab, around the tab bar it is
  /// given. By default it is the tab bar alone.
  final Widget Function(HomeTab home, TabBarBuilder tabBar) bottomBar;

  /// Whether a sideways swipe may move between tabs now.
  final bool Function(BuildContext context) canSwipe;

  static Widget _tabBarAlone(HomeTab home, TabBarBuilder tabBar) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.dockEdge),
    child: tabBar(),
  );

  static bool _always(BuildContext context) => true;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  late final _slide = TabSlideController(
    vsync: this,
    count: widget.destinations.length,
    slideDuration: () => AppMotion.duration(context, AppMotion.move),
  );

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardVisibility(
      child: Scaffold(
        extendBody: true,
        body: ScreenBackground(
          child: Stack(
            fit: StackFit.expand,
            children: [_body(context), const BottomFade()],
          ),
        ),
        bottomNavigationBar: FloatingBottomBar(
          child: ListenableBuilder(
            listenable: _slide,
            builder: (_, _) => widget.bottomBar(_home(), _tabBar),
          ),
        ),
      ),
    );
  }

  Widget _tabBar({double? contentWidth}) => GlassTabBar(
    destinations: widget.destinations,
    selectedIndex: _slide.selectedIndex,
    position: _slide.position,
    onSelected: _slide.slideTo,
    contentWidth: contentWidth,
  );

  HomeTab _home() => HomeTab(
    label: widget.destinations.first.label,
    isSelected: _slide.selectedIndex == 0,
    select: () => _slide.slideTo(0),
  );

  Widget _body(BuildContext context) => SwipeableTabPages(
    pages: [
      for (final destination in widget.destinations)
        destination.builder(context),
    ],
    slide: _slide,
    canSwipe: widget.canSwipe(context),
  );
}
