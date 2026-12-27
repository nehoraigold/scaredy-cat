import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';

/// The root page: the selected tab's screen above a bottom navigation bar.
///
/// Every tab stays mounted, so moving between tabs never loses a tab's state.
class AppShell extends StatefulWidget {
  const AppShell({
    required this.destinations,
    this.aboveNavigationBar = const SizedBox.shrink(),
    super.key,
  });

  final List<AppDestination> destinations;

  /// Shown on every tab, right above the navigation bar.
  final Widget aboveNavigationBar;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(child: _body(context)),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [widget.aboveNavigationBar, _navigationBar()],
      ),
    );
  }

  Widget _navigationBar() => NavigationBar(
    selectedIndex: _selectedIndex,
    onDestinationSelected: (index) => setState(() => _selectedIndex = index),
    destinations: [
      for (final destination in widget.destinations)
        NavigationDestination(
          icon: Icon(destination.icon),
          selectedIcon: Icon(destination.selectedIcon),
          label: destination.label,
        ),
    ],
  );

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
