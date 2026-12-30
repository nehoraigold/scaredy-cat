import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Checks on the generated launch splash files. Each takes the file's text
/// and returns its problems, so a test can also feed it broken input
/// (why: #374 E-2).
abstract final class SplashChecks {
  /// Anything that paints white, or the theme's light-mode default.
  static const whiteMarkers = [
    '#FFFFFF',
    '@android:color/white',
    '?android:colorBackground',
    'red="1" green="1" blue="1"',
  ];

  /// [color] as `#RRGGBB`, the way Android resources write it.
  static String hex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// The file at [path], or a failure that names it.
  static String read(String path) {
    final file = File(path);
    if (!file.existsSync()) fail('Missing generated splash file: $path');
    return file.readAsStringSync();
  }

  static List<String> whiteIn(String text) => [
    for (final marker in whiteMarkers)
      if (text.toUpperCase().contains(marker.toUpperCase())) 'white: $marker',
  ];

  /// The `LaunchTheme` style element of a `styles.xml`.
  static String launchTheme(String styles) {
    final match = RegExp(r'<style name="LaunchTheme"[\s\S]*?</style>')
        .firstMatch(styles);
    return match?.group(0) ?? '';
  }

  /// The `name` → value pairs of a style's items.
  static Map<String, String> items(String style) => {
    for (final match in RegExp(
      r'<item name="([^"]+)">([^<]*)</item>',
    ).allMatches(style))
      match.group(1)!: match.group(2)!,
  };

  /// A `launch_background.xml` with a full-bleed background layer under a
  /// centered cat.
  static List<String> launchBackgroundProblems(String xml) => [
    if (!xml.contains(
      'android:gravity="fill" android:src="@drawable/background"',
    ))
      'no full-bleed @drawable/background layer',
    if (!xml.contains(
      'android:gravity="center" android:src="@drawable/splash"',
    ))
      'no centered @drawable/splash layer',
    ...whiteIn(xml),
  ];

  /// A pre-Android-12 `LaunchTheme` that shows the launch drawable.
  static List<String> launchThemeProblems(String styles) {
    final theme = launchTheme(styles);
    return [
      if (theme.isEmpty) 'no LaunchTheme',
      if (items(theme)['android:windowBackground'] !=
          '@drawable/launch_background')
        'LaunchTheme does not show @drawable/launch_background',
      ...whiteIn(theme),
    ];
  }

  /// An Android 12+ `LaunchTheme`: [background], the cat, and no branding.
  static List<String> android12Problems(String styles, Color background) {
    final theme = launchTheme(styles);
    final values = items(theme);
    return [
      if (values['android:windowSplashScreenBackground'] != hex(background))
        'windowSplashScreenBackground is not ${hex(background)}',
      if (values['android:windowSplashScreenAnimatedIcon'] !=
          '@drawable/android12splash')
        'no windowSplashScreenAnimatedIcon',
      for (final name in values.keys)
        if (name.contains('Branding') || name.contains('IconBackground'))
          '$name is set',
      ...whiteIn(theme),
    ];
  }
}
