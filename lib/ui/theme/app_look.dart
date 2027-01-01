import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_colors.dart';

/// Everything that changes when the app's look changes, derived from one
/// [AppPalette].
///
/// Looks are compared by identity, so keep each one in a long-lived instance
/// and never build one inside a `build` method.
final class AppLook extends ThemeExtension<AppLook> {
  AppLook(this.palette);

  static final AppLook standard = AppLook(const AppPalette());

  /// The theme's look, or [standard] where the theme has none.
  static AppLook of(BuildContext context) =>
      Theme.of(context).extension<AppLook>() ?? standard;

  final AppPalette palette;

  late final ColorScheme colorScheme = AppColorScheme.from(palette);
  late final AppSurfaceColors surface = AppSurfaceColors(palette);
  late final AppGlassColors glass = AppGlassColors(palette);
  late final AppTimerColors timer = AppTimerColors(palette);
  late final AppGradients gradients = AppGradients(palette);
  late final AppElevation elevation = AppElevation(palette);

  @override
  AppLook copyWith() => this;

  /// A look is switched whole, never blended.
  @override
  AppLook lerp(AppLook? other, double t) => t < 0.5 ? this : other ?? this;
}
