import 'package:material_ui/material_ui.dart';

/// The switch's look. An off switch draws its thumb and track border in
/// `onSurfaceVariant`, because the default `outline` is too faint to see on a
/// card in a dark theater. Every other state keeps the Material default.
///
/// The state properties are maps rather than closures, so two builds of the
/// theme compare equal.
abstract final class AppSwitchTheme {
  static SwitchThemeData of(ColorScheme colors) {
    final off = WidgetStateProperty<Color?>.fromMap({
      WidgetState.selected: null,
      WidgetState.disabled: null,
      WidgetState.any: colors.onSurfaceVariant,
    });
    return SwitchThemeData(thumbColor: off, trackOutlineColor: off);
  }
}
