import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/keyboard_visibility.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';
import 'package:scaredy_cat/ui/navigation/tabs/swipeable_tab_pages.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_dock.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_slide_controller.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The root page: the selected tab's screen, scrolling behind a floating
/// bottom bar over a dark fade. A tab tap or a sideways swipe slides between
/// tabs.
///
/// Every tab stays mounted, so moving between tabs never loses a tab's state.
class AppShell extends StatefulWidget {
  const AppShell({
    required this.destinations,
    this.aboveNavigationBar = const SizedBox.shrink(),
    this.wrapBottomBar = _unchanged,
    this.dockAction,
    this.canSwipe = _always,
    super.key,
  });

  final List<AppDestination> destinations;

  /// Shown on every tab, right above the navigation bar.
  final Widget aboveNavigationBar;

  /// Lets the app replace the whole bottom bar, such as while searching.
  final Widget Function(Widget bottomBar) wrapBottomBar;

  /// A round glass button beside the tab bar on every tab.
  final Widget Function(HomeTab home)? dockAction;

  /// Whether a sideways swipe may move between tabs now.
  final bool Function(BuildContext context) canSwipe;

  static Widget _unchanged(Widget bottomBar) => bottomBar;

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
          // Around the wrapper, not inside the bar, so a bar the wrapper is
          // fading out keeps the selection it had.
          child: ListenableBuilder(
            listenable: _slide,
            builder: (_, _) => widget.wrapBottomBar(_bottomBar()),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      widget.aboveNavigationBar,
      TabDock(
        destinations: widget.destinations,
        selectedIndex: _slide.selectedIndex,
        position: _slide.position,
        onSelected: _slide.slideTo,
        action: widget.dockAction?.call(_home()),
      ),
    ],
  );

  HomeTab _home() => HomeTab(
    label: widget.destinations.first.label,
    isSelected: _slide.selectedIndex == 0,
    select: () => _slide.cutTo(0),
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
