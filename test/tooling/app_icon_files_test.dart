import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

import 'png_image.dart';

final _argb = AppColors.background.toARGB32();

/// AppColors.background as 0xRRGGBBAA, the order [PngImage.rgbaAt] returns.
final _background = (_argb << 8 | _argb >>> 24) & 0xFFFFFFFF;

/// AppColors.background as the `#RRGGBB` the native files use.
final _backgroundHex =
    '#${(_argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
const _source = 'tool/app_icon';
const _config = '$_source/flutter_launcher_icons.yaml';
const _androidRes = 'android/app/src/main/res';
const _iosIcons = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
const _densities = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];
const _webIcons = [
  'web/favicon.png',
  'web/icons/Icon-192.png',
  'web/icons/Icon-512.png',
  'web/icons/Icon-maskable-192.png',
  'web/icons/Icon-maskable-512.png',
];

String _read(String path) => File(path).readAsStringSync();

List<int> _corners(PngImage png) => [
  png.rgbaAt(0, 0),
  png.rgbaAt(png.width - 1, 0),
  png.rgbaAt(0, png.height - 1),
  png.rgbaAt(png.width - 1, png.height - 1),
];

/// Whether any pixel outside the central 66% square has some opacity.
bool _paintsOutsideSafeZone(PngImage png) {
  final margin = (png.width * 0.17).floor();
  for (var y = 0; y < png.height; y++) {
    for (var x = 0; x < png.width; x++) {
      final inside =
          x >= margin &&
          x < png.width - margin &&
          y >= margin &&
          y < png.height - margin;
      if (!inside && png.alphaAt(x, y) != 0) return true;
    }
  }
  return false;
}

/// Whether any pixel outside the maskable safe circle (80% of the width)
/// differs from the background.
bool _paintsOutsideMaskableCircle(PngImage png) {
  final center = (png.width - 1) / 2;
  final radius = png.width * 0.4;
  for (var y = 0; y < png.height; y++) {
    for (var x = 0; x < png.width; x++) {
      final dx = x - center;
      final dy = y - center;
      final outside = dx * dx + dy * dy > radius * radius;
      if (outside && png.rgbaAt(x, y) != _background) return true;
    }
  }
  return false;
}

void main() {
  test('#376 AC-1: the expected colour comes from AppColors.background', () {
    expect(_background, 0x08060CFF);
    expect(_backgroundHex, '#08060C');
  });

  test('#376 AC-3: the icon config uses only the background colour', () {
    final config = _read(_config)
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('#'))
        .join('\n');
    final hexes = RegExp(r'#[0-9A-Fa-f]{6}\b').allMatches(config);

    expect(hexes.map((match) => match[0]), [
      _backgroundHex,
      _backgroundHex,
      _backgroundHex,
    ], reason: _config);
    for (final key in [
      'adaptive_icon_background',
      'background_color',
      'theme_color',
    ]) {
      expect(config, contains('$key: "$_backgroundHex"'), reason: key);
    }
  });

  testWidgets('#159 AC-16, #376 AC-2: the icon sources are 1024 px, '
      'opaque and safe', (tester) async {
    await tester.runAsync(() async {
      final icon = await PngImage.read('$_source/icon.png');
      final foreground = await PngImage.read('$_source/icon_foreground.png');

      expect([icon.width, icon.height], [1024, 1024]);
      expect(_corners(icon), everyElement(_background), reason: 'icon.png');
      expect([foreground.width, foreground.height], [1024, 1024]);
      expect(_corners(foreground).map((pixel) => pixel & 0xFF), [0, 0, 0, 0]);
      expect(_paintsOutsideSafeZone(foreground), isFalse);
    });
  });

  testWidgets('#376 AC-2: the web icon source keeps the cat in the maskable '
      'circle', (tester) async {
    await tester.runAsync(() async {
      final web = await PngImage.read('$_source/icon_web.png');

      expect([web.width, web.height], [1024, 1024]);
      expect(_corners(web), everyElement(_background), reason: 'icon_web.png');
      expect(_paintsOutsideMaskableCircle(web), isFalse);
    });
  });

  test('#159 AC-17, #376 AC-4, AC-8: Android has the adaptive icon and '
      'every density', () {
    final adaptive = _read('$_androidRes/mipmap-anydpi-v26/ic_launcher.xml');
    expect(adaptive, contains('@color/ic_launcher_background'));
    expect(adaptive, contains('@drawable/ic_launcher_foreground'));
    expect(
      _read('$_androidRes/values/colors.xml'),
      contains('<color name="ic_launcher_background">$_backgroundHex</color>'),
    );
    for (final density in _densities) {
      final legacy = '$_androidRes/mipmap-$density/ic_launcher.png';
      final foreground =
          '$_androidRes/drawable-$density/ic_launcher_foreground.png';
      expect(File(legacy).existsSync(), isTrue, reason: legacy);
      expect(File(foreground).existsSync(), isTrue, reason: foreground);
    }
  });

  testWidgets('#376 AC-8: the legacy Android icons use the background colour', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final density in _densities) {
        final legacy = '$_androidRes/mipmap-$density/ic_launcher.png';
        final png = await PngImage.read(legacy);
        expect(_corners(png), everyElement(_background), reason: legacy);
      }
    });
  });

  testWidgets('#159 AC-18, #376 AC-7: every iOS icon exists, has no alpha '
      'and uses the background colour', (tester) async {
    final contents =
        jsonDecode(_read('$_iosIcons/Contents.json')) as Map<String, Object?>;
    final images = (contents['images']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .map((image) => image['filename']! as String)
        .toSet();

    expect(images, isNotEmpty);
    await tester.runAsync(() async {
      for (final name in images) {
        final png = await PngImage.read('$_iosIcons/$name');
        expect(png.hasAlphaChannel, isFalse, reason: name);
        expect(_corners(png), everyElement(_background), reason: name);
      }
    });
  });

  testWidgets('#159 AC-19, #376 AC-5, AC-6: the web icons and manifest use '
      'the background colour', (tester) async {
    final manifest =
        jsonDecode(_read('web/manifest.json')) as Map<String, Object?>;
    expect(manifest['background_color'], _backgroundHex);
    expect(manifest['theme_color'], _backgroundHex);
    await tester.runAsync(() async {
      for (final path in _webIcons) {
        final png = await PngImage.read(path);
        expect(_corners(png), everyElement(_background), reason: path);
      }
    });
  });
}
