import 'package:material_ui/material_ui.dart';

/// One group on the Settings screen: a heading over its rows. Each row
/// builder returns a widget that watches its own setting's state holder.
class SettingsSection {
  const SettingsSection({required this.title, required this.rows});

  final String title;
  final List<WidgetBuilder> rows;
}
