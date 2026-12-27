import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The bottom navigation bar's look. It is transparent, because the glass
/// capsule around it paints the fill. The selected tab sits in a pill and is
/// `secondary` with a heavier label, so selection shows by weight and icon
/// shape, not color alone.
///
/// The state properties are maps rather than closures, so two builds of the
/// theme compare equal.
abstract final class AppNavigationBarTheme {
  static const FontWeight _selectedLabelWeight = FontWeight.w700;

  static NavigationBarThemeData of(ColorScheme colors, TextTheme text) =>
      NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        height: AppSizes.dock,
        indicatorColor: colors.surfaceContainerHighest,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.fromMap({
          WidgetState.selected: IconThemeData(
            size: AppSizes.dockIcon,
            color: colors.secondary,
          ),
          WidgetState.any: IconThemeData(
            size: AppSizes.dockIcon,
            color: colors.onSurfaceVariant,
          ),
        }),
        labelTextStyle: WidgetStateProperty.fromMap({
          WidgetState.selected: text.labelMedium?.copyWith(
            color: colors.secondary,
            fontWeight: _selectedLabelWeight,
          ),
          WidgetState.any: text.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        }),
      );
}
