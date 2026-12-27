import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';
import 'package:scaredy_cat/ui/theme/app_navigation_bar_theme.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

const _colors = AppColorScheme.dark;
const _selected = {WidgetState.selected};
const _unselected = <WidgetState>{};

void main() {
  final theme = AppNavigationBarTheme.of(_colors, AppTypography.textTheme);

  test('AC-14, #200: the bar is flat and transparent inside its glass, '
      'dock high, with a pill indicator', () {
    expect(theme.backgroundColor, Colors.transparent);
    expect(theme.elevation, 0);
    expect(theme.height, AppSizes.dock);
    expect(theme.indicatorColor, _colors.surfaceContainerHighest);
    expect(theme.indicatorShape, const StadiumBorder());
    expect(theme.labelBehavior, NavigationDestinationLabelBehavior.alwaysShow);
  });

  test('#199 AC-11: selected is secondary, unselected onSurfaceVariant', () {
    expect(theme.iconTheme!.resolve(_selected)!.color, _colors.secondary);
    expect(
      theme.iconTheme!.resolve(_unselected)!.color,
      _colors.onSurfaceVariant,
    );
    expect(theme.labelTextStyle!.resolve(_selected)!.color, _colors.secondary);
    expect(
      theme.labelTextStyle!.resolve(_unselected)!.color,
      _colors.onSurfaceVariant,
    );
  });

  test('AC-14: selected and unselected labels differ in weight', () {
    final selected = theme.labelTextStyle!.resolve(_selected)!;
    final unselected = theme.labelTextStyle!.resolve(_unselected)!;

    expect(selected.fontWeight, isNot(unselected.fontWeight));
  });

  test('AC-14: AppTheme uses the navigation bar theme', () {
    expect(AppTheme.build().navigationBarTheme, theme);
  });
}
