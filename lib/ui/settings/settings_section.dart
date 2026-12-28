import 'package:material_ui/material_ui.dart';

/// One group on a Settings area's screen: an optional heading over its rows.
/// Each row builder returns a widget that watches its own setting's state
/// holder.
class SettingsSection {
  const SettingsSection({required this.rows, this.title});

  /// Null shows the rows' card with no heading above it.
  final String? title;
  final List<WidgetBuilder> rows;
}
