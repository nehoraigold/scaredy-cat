import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The floating glass tab bar, with the selected tab's round glass action,
/// if it has one, beside it.
class TabDock extends StatelessWidget {
  const TabDock({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final action = destinations[selectedIndex].dockAction;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.dockEdge),
      child: Row(
        spacing: AppSpacing.dockGap,
        children: [
          Expanded(
            child: GlassTabBar(
              destinations: destinations,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
            ),
          ),
          ?action?.call(context),
        ],
      ),
    );
  }
}
