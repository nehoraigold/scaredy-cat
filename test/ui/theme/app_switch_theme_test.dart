import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';
import 'package:scaredy_cat/ui/theme/app_switch_theme.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import 'contrast_ratio.dart';

const _colors = AppColorScheme.dark;
const _off = <WidgetState>{};
const _on = {WidgetState.selected};

/// WCAG's minimum for the parts of a control that show its state.
const _controlMinimum = 3.0;

void main() {
  final theme = AppSwitchTheme.of(_colors);

  test(
    'AC-17: an off switch draws thumb and track border in onSurfaceVariant',
    () {
      expect(theme.thumbColor!.resolve(_off), _colors.onSurfaceVariant);
      expect(theme.trackOutlineColor!.resolve(_off), _colors.onSurfaceVariant);
    },
  );

  test('AC-17: the off thumb and border stand out on a settings row', () {
    final ratio = contrastRatio(
      theme.thumbColor!.resolve(_off)!,
      _colors.surfaceContainer,
    );

    expect(ratio, greaterThanOrEqualTo(_controlMinimum));
  });

  test('on and disabled switches keep the Material defaults', () {
    for (final states in [
      _on,
      {WidgetState.disabled},
    ]) {
      expect(theme.thumbColor!.resolve(states), isNull);
      expect(theme.trackOutlineColor!.resolve(states), isNull);
    }
  });

  test('the app theme uses it, and two builds compare equal', () {
    expect(AppTheme.build().switchTheme, theme);
    expect(AppSwitchTheme.of(_colors), theme);
  });
}
