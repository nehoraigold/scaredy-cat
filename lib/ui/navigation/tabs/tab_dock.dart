import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The floating glass tab bar, with a round glass [action], if given, beside
/// it.
class TabDock extends StatelessWidget {
  const TabDock({
    required this.destinations,
    required this.selectedIndex,
    required this.position,
    required this.onSelected,
    this.action,
    super.key,
  });

  final List<AppDestination> destinations;
  final int selectedIndex;

  /// The tab position the pill follows; see [GlassTabBar.position].
  final Animation<double> position;
  final ValueChanged<int> onSelected;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.dockEdge),
      child: Row(
        spacing: AppSpacing.dockGap,
        children: [
          Expanded(
            child: GlassTabBar(
              destinations: destinations,
              selectedIndex: selectedIndex,
              position: position,
              onSelected: onSelected,
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
