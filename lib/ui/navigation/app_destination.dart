import 'package:material_ui/material_ui.dart';

/// One bottom-navigation tab. The selected tab shows [selectedIcon], a filled
/// glyph, and the others [icon], an outlined one, so selection never depends
/// on color alone.
class AppDestination {
  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
    this.dockAction,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final WidgetBuilder builder;

  /// A round glass button beside the tab bar, shown only while this tab is
  /// selected.
  final WidgetBuilder? dockAction;
}
