import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass_tab.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/components/sliding_pill.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The glass capsule of tabs, one [GlassTab] per destination sharing the
/// width equally over one [SlidingPill]. Our own widget rather than
/// Material's `NavigationBar`, which can't put the selected pill around both
/// icon and label.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  static const _pill = BoxDecoration(
    color: AppGlassColors.tabPill,
    borderRadius: AppRadius.tabPillCorners,
  );

  // Padded inside the edge, as CSS pads inside a border.
  static final _edge = GlassTint.plain.edge.width;

  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => GlassSurface(
    borderRadius: _capsule,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.dock),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.tabBarPadding + _edge),
        child: IntrinsicHeight(
          child: Stack(
            children: [
              Positioned.fill(
                child: SlidingPill(
                  selectedIndex: selectedIndex,
                  count: destinations.length,
                  decoration: _pill,
                ),
              ),
              Row(children: _tabs()),
            ],
          ),
        ),
      ),
    ),
  );

  List<Widget> _tabs() => [
    for (var index = 0; index < destinations.length; index++)
      Expanded(
        child: GlassTab(
          label: destinations[index].label,
          glyph: destinations[index].glyph,
          isSelected: index == selectedIndex,
          position: index,
          count: destinations.length,
          onTap: () => onSelected(index),
        ),
      ),
  ];
}
