import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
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

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final action = destinations[selectedIndex].dockAction;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(
            child: GlassSurface(borderRadius: _capsule, child: _tabs(context)),
          ),
          ?action?.call(context),
        ],
      ),
    );
  }

  // The dock pads for the home indicator itself, so the bar must not again.
  Widget _tabs(BuildContext context) => MediaQuery.removePadding(
    context: context,
    removeBottom: true,
    child: NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      destinations: [
        for (final destination in destinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: destination.label,
          ),
      ],
    ),
  );
}
