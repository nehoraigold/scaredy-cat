import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

import 'app_icon_paths.dart';
import 'native_color.dart';

final _backgroundHex = NativeColor.hex(AppColors.background);

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('#376 AC-3: the icon config uses only the background colour', () {
    final config = _read(AppIconPaths.config)
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('#'))
        .join('\n');
    final hexes = RegExp(r'#[0-9A-Fa-f]{6}\b').allMatches(config);

    expect(hexes.map((match) => match[0]), [
      _backgroundHex,
      _backgroundHex,
      _backgroundHex,
    ], reason: AppIconPaths.config);
    for (final key in [
      'adaptive_icon_background',
      'background_color',
      'theme_color',
    ]) {
      expect(config, contains('$key: "$_backgroundHex"'), reason: key);
    }
  });

  test('#159 AC-17, #376 AC-4, AC-8: Android has the adaptive icon and '
      'every density', () {
    const res = AppIconPaths.androidRes;
    final adaptive = _read('$res/mipmap-anydpi-v26/ic_launcher.xml');
    expect(adaptive, contains('@color/ic_launcher_background'));
    expect(adaptive, contains('@drawable/ic_launcher_foreground'));
    expect(
      _read('$res/values/colors.xml'),
      contains('<color name="ic_launcher_background">$_backgroundHex</color>'),
    );
    for (final density in AppIconPaths.densities) {
      final legacy = '$res/mipmap-$density/ic_launcher.png';
      final foreground = '$res/drawable-$density/ic_launcher_foreground.png';
      expect(File(legacy).existsSync(), isTrue, reason: legacy);
      expect(File(foreground).existsSync(), isTrue, reason: foreground);
    }
  });

  test('#159 AC-19, #376 AC-5, AC-6: the web manifest uses the background '
      'colour', () {
    final manifest =
        jsonDecode(_read(AppIconPaths.manifest)) as Map<String, Object?>;
    expect(manifest['background_color'], _backgroundHex);
    expect(manifest['theme_color'], _backgroundHex);
  });
}
