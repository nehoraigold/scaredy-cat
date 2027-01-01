import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/choices/cell_pill.dart';
import 'package:scaredy_cat/ui/components/glass/fixed_width_content.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The glass capsule of tabs, one [GlassTab] per destination sharing the
/// width equally over one [CellPill]. Our own widget rather than Material's
/// `NavigationBar`, which can't put the selected pill around both icon and
/// label.
///
/// The pill and each tab's selected look follow [position], the tab position
/// the pages also follow, so pill and page agree everywhere but past the ends.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    required this.destinations,
    required this.selectedIndex,
    required this.position,
    required this.onSelected,
    this.contentWidth,
    super.key,
  });

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  final List<AppDestination> destinations;

  /// The selected tab, for screen readers.
  final int selectedIndex;

  /// The tab position, in tabs: whole at rest, fractional while moving.
  final Animation<double> position;
  final ValueChanged<int> onSelected;

  /// How wide the tabs are laid out, from the bar's start; the bar clips what
  /// doesn't fit. Null for as wide as the bar.
  final double? contentWidth;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    // Padded inside the edge, as CSS pads inside a border.
    final edge = GlassTint.plain.edgeIn(look).width;
    return GlassSurface(
      borderRadius: _capsule,
      child: FixedWidthContent(
        width: contentWidth,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.dock),
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.tabBarPadding + edge),
            child: IntrinsicHeight(child: _following(look.glass.tabPill)),
          ),
        ),
      ),
    );
  }

  Widget _following(Color pillColor) {
    final pill = BoxDecoration(
      color: pillColor,
      borderRadius: AppRadius.tabPillCorners,
    );
    return AnimatedBuilder(
      animation: position,
      builder: (_, _) => _pillAndTabs(position.value, pill),
    );
  }

  Widget _pillAndTabs(double shown, BoxDecoration pill) => Stack(
    children: [
      Positioned.fill(
        child: CellPill(
          cell: shown,
          count: destinations.length,
          decoration: pill,
        ),
      ),
      Row(children: _tabs(shown)),
    ],
  );

  List<Widget> _tabs(double shown) => [
    for (var index = 0; index < destinations.length; index++)
      Expanded(
        child: GlassTab(
          label: destinations[index].label,
          glyph: destinations[index].glyph,
          isSelected: index == selectedIndex,
          selection: (1 - (shown - index).abs()).clamp(0.0, 1.0),
          position: index,
          count: destinations.length,
          onTap: () => onSelected(index),
        ),
      ),
  ];
}
