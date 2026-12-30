import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/home_tab.dart';
import 'package:scaredy_cat/ui/navigation/swipeable_tab_pages.dart';
import 'package:scaredy_cat/ui/navigation/tab_dock.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The root page: the selected tab's screen, scrolling behind a floating
/// bottom bar over a dark fade. A sideways swipe moves between tabs.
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
  var _selectedIndex = 0;

  // The tab position, in tabs, that the pages and the pill both follow.
  late final _position = AnimationController(
    vsync: this,
    upperBound: (widget.destinations.length - 1).toDouble(),
  );

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: ScreenBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [_body(context), const BottomFade()],
        ),
      ),
      bottomNavigationBar: FloatingBottomBar(
        child: widget.wrapBottomBar(_bottomBar()),
      ),
    );
  }

  Widget _bottomBar() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      widget.aboveNavigationBar,
      TabDock(
        destinations: widget.destinations,
        selectedIndex: _selectedIndex,
        position: _position,
        onSelected: _select,
        action: widget.dockAction?.call(_home()),
      ),
    ],
  );

  HomeTab _home() => HomeTab(
    label: widget.destinations.first.label,
    isSelected: _selectedIndex == 0,
    select: () => _select(0),
  );

  // The content cuts at once, while the pill slides over to the tab.
  void _select(int index) {
    setState(() => _selectedIndex = index);
    _position.animateTo(
      index.toDouble(),
      duration: AppMotion.duration(context, AppMotion.move),
      curve: AppMotion.standard,
    );
  }

  void _settled(int index) => setState(() => _selectedIndex = index);

  Widget _body(BuildContext context) => SwipeableTabPages(
    pages: [
      for (final destination in widget.destinations)
        destination.builder(context),
    ],
    selectedIndex: _selectedIndex,
    position: _position,
    onSettled: _settled,
    canSwipe: widget.canSwipe(context),
  );
}
