import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

import 'app_icon_paths.dart';
import 'native_color.dart';
import 'png_image.dart';

final _background = NativeColor.rgba(AppColors.background);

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
  const source = AppIconPaths.source;

  testWidgets('#159 AC-16, #376 AC-2: the icon sources are 1024 px, '
      'opaque and safe', (tester) async {
    await tester.runAsync(() async {
      final icon = await PngImage.read('$source/icon.png');
      final foreground = await PngImage.read('$source/icon_foreground.png');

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
      final web = await PngImage.read('$source/icon_web.png');

      expect([web.width, web.height], [1024, 1024]);
      expect(_corners(web), everyElement(_background), reason: 'icon_web.png');
      expect(_paintsOutsideMaskableCircle(web), isFalse);
    });
  });

  testWidgets('#376 AC-8: the legacy Android icons use the background colour', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final density in AppIconPaths.densities) {
        final legacy =
            '${AppIconPaths.androidRes}/mipmap-$density/ic_launcher.png';
        final png = await PngImage.read(legacy);
        expect(_corners(png), everyElement(_background), reason: legacy);
      }
    });
  });

  testWidgets('#159 AC-18, #376 AC-7: every iOS icon exists, has no alpha '
      'and uses the background colour', (tester) async {
    const icons = AppIconPaths.iosIcons;
    final contents = jsonDecode(
      File('$icons/Contents.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final images = (contents['images']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .map((image) => image['filename']! as String)
        .toSet();

    expect(images, isNotEmpty);
    await tester.runAsync(() async {
      for (final name in images) {
        final png = await PngImage.read('$icons/$name');
        expect(png.hasAlphaChannel, isFalse, reason: name);
        expect(_corners(png), everyElement(_background), reason: name);
      }
    });
  });

  testWidgets('#159 AC-19, #376 AC-5, AC-6: the web icons use the background '
      'colour', (tester) async {
    await tester.runAsync(() async {
      for (final path in AppIconPaths.webIcons) {
        final png = await PngImage.read(path);
        expect(_corners(png), everyElement(_background), reason: path);
      }
    });
  });
}
