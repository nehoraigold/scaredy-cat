import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/home_tab.dart';
import 'package:scaredy_cat/ui/navigation/tab_dock.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The root page: the selected tab's screen, scrolling behind a floating
/// bottom bar over a dark fade.
///
/// Every tab stays mounted, so moving between tabs never loses a tab's state.
class AppShell extends StatefulWidget {
  const AppShell({
    required this.destinations,
    this.aboveNavigationBar = const SizedBox.shrink(),
    this.wrapBottomBar = _unchanged,
    this.dockAction,
    super.key,
  });

  final List<AppDestination> destinations;

  /// Shown on every tab, right above the navigation bar.
  final Widget aboveNavigationBar;

  /// Lets the app replace the whole bottom bar, such as while searching.
  final Widget Function(Widget bottomBar) wrapBottomBar;

  /// A round glass button beside the tab bar on every tab.
  final Widget Function(HomeTab home)? dockAction;

  static Widget _unchanged(Widget bottomBar) => bottomBar;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: ScreenBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [_body(context), _bottomFade()],
        ),
      ),
      bottomNavigationBar: BackdropGroup(
        child: Padding(
          padding: EdgeInsets.only(bottom: _bottomInset(context)),
          child: widget.wrapBottomBar(_bottomBar()),
        ),
      ),
    );
  }

  // Scaffold never lifts its bottom bar above the keyboard, so the bar does.
  // On iOS it overlaps the home indicator inset, as the system's bars do.
  static double _bottomInset(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboard > 0) return keyboard + AppSpacing.sm;
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final system = MediaQuery.paddingOf(context).bottom;
    final overlap = isIOS ? AppSpacing.iosHomeIndicatorOverlap : 0.0;
    return max(system - overlap, AppSpacing.floatingBarGap);
  }

  static Widget _bottomFade() => const Align(
    alignment: Alignment.bottomCenter,
    child: IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.bottomFadeHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.bottomFade),
        ),
      ),
    ),
  );

  Widget _bottomBar() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      widget.aboveNavigationBar,
      TabDock(
        destinations: widget.destinations,
        selectedIndex: _selectedIndex,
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

  void _select(int index) => setState(() => _selectedIndex = index);

  Widget _body(BuildContext context) {
    final destinations = widget.destinations;
    return IndexedStack(
      index: _selectedIndex,
      children: [
        for (var index = 0; index < destinations.length; index++)
          TickerMode(
            enabled: index == _selectedIndex,
            child: destinations[index].builder(context),
          ),
      ],
    );
  }
}
