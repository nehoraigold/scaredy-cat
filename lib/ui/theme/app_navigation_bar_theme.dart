import 'package:material_ui/material_ui.dart';

/// The bottom navigation bar's look. The selected tab is `secondary` with a
/// heavier label, so selection shows by weight and icon shape, not color
/// alone.
///
/// The state properties are maps rather than closures, so two builds of the
/// theme compare equal.
abstract final class AppNavigationBarTheme {
  static const FontWeight _selectedLabelWeight = FontWeight.w700;

  static NavigationBarThemeData of(ColorScheme colors, TextTheme text) =>
      NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        elevation: 0,
        indicatorColor: colors.surfaceContainerHighest,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.fromMap({
          WidgetState.selected: IconThemeData(color: colors.secondary),
          WidgetState.any: IconThemeData(color: colors.onSurfaceVariant),
        }),
        labelTextStyle: WidgetStateProperty.fromMap({
          WidgetState.selected: text.labelLarge?.copyWith(
            color: colors.secondary,
            fontWeight: _selectedLabelWeight,
          ),
          WidgetState.any: text.labelLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        }),
      );
}
