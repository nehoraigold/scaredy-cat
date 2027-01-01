import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The app's [ThemeData], in one place so the app and golden tests share it.
abstract final class AppTheme {
  /// The theme of [look], or of [AppLook.standard] when it's null.
  static ThemeData build({AppLook? look}) => _themeOf(look ?? AppLook.standard);

  static ThemeData _themeOf(AppLook look) => ThemeData(
    useMaterial3: true,
    colorScheme: look.colorScheme,
    extensions: [look],
    textTheme: AppTypography.textTheme,
    filledButtonTheme: const FilledButtonThemeData(style: _silent),
    elevatedButtonTheme: const ElevatedButtonThemeData(style: _silent),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: _silent),
    textButtonTheme: const TextButtonThemeData(style: _silent),
    iconButtonTheme: const IconButtonThemeData(style: _silent),
    listTileTheme: const ListTileThemeData(enableFeedback: false),
    tooltipTheme: const TooltipThemeData(enableFeedback: false),
  );

  // Android's tap feedback is a click sound and its long-press feedback is
  // the same buzz as a scare alert; the app must stay silent in a theater.
  //
  // With no animation, a button's label and edge take a new look's colors at
  // once instead of fading to them.
  static const _silent = ButtonStyle(
    enableFeedback: false,
    animationDuration: Duration.zero,
  );
}
