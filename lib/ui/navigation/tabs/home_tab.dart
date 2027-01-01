import 'package:material_ui/material_ui.dart';

/// The first destination, the one the app opens on, as the bottom bar sees
/// it.
class HomeTab {
  const HomeTab({
    required this.label,
    required this.isSelected,
    required this.select,
  });

  final String label;
  final bool isSelected;

  /// Selects the tab, sliding to it if another one shows.
  final VoidCallback select;
}
