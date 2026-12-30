import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

import 'ios_launch_screen_checks.dart';
import 'png_image.dart';
import 'splash_checks.dart';
import 'splash_png_checks.dart';

const _res = 'android/app/src/main/res';
const _assets = 'ios/Runner/Assets.xcassets';
const _storyboard = 'ios/Runner/Base.lproj/LaunchScreen.storyboard';
const _launchBackgrounds = [
  '$_res/drawable/launch_background.xml',
  '$_res/drawable-v21/launch_background.xml',
];
const _launchStyles = ['$_res/values', '$_res/values-night'];
const _android12Styles = ['$_res/values-v31', '$_res/values-night-v31'];

/// AppColors.background as opaque 0xRRGGBBAA.
final _backgroundRgba =
    (AppColors.background.toARGB32() << 8 | 0xFF) & 0xFFFFFFFF;

String _styles(String folder) => SplashChecks.read('$folder/styles.xml');

/// Whether a `drawable*` folder holds `<name>.png`.
bool _hasDrawable(String name) =>
    Directory(_res)
        .listSync()
        .whereType<Directory>()
        .where((folder) => folder.path.split('/').last.startsWith('drawable'))
        .any((folder) => File('${folder.path}/$name.png').existsSync());

void main() {
  testWidgets('#374 AC-1: iOS shows the cat centered on background', (
    tester,
  ) async {
    final storyboard = SplashChecks.read(_storyboard);
    expect(
      IosLaunchScreenChecks.storyboardProblems(
        storyboard,
        AppColors.background,
      ),
      isEmpty,
    );
    const cats = '$_assets/LaunchImage.imageset';
    expect(
      IosLaunchScreenChecks.imageSetProblems(
        SplashChecks.read('$cats/Contents.json'),
        (name) => File('$cats/$name').existsSync(),
      ),
      isEmpty,
    );
    await tester.runAsync(() async {
      final background = await PngImage.read(
        '$_assets/LaunchBackground.imageset/background.png',
      );
      final cat = await PngImage.read(
        '$_assets/LaunchImage.imageset/LaunchImage@3x.png',
      );
      expect(SplashPngChecks.isSolid(background, _backgroundRgba), isTrue);
      expect(SplashPngChecks.sourceProblems(cat, 504), isEmpty);
    });
  });

  testWidgets('#374 AC-2: Android < 12 layers the cat over background', (
    tester,
  ) async {
    for (final path in _launchBackgrounds) {
      final xml = SplashChecks.read(path);
      expect(SplashChecks.launchBackgroundProblems(xml), isEmpty, reason: path);
    }
    expect(_hasDrawable('splash'), isTrue);
    expect(_hasDrawable('background'), isTrue);
    for (final folder in _launchStyles) {
      final problems = SplashChecks.launchThemeProblems(_styles(folder));
      expect(problems, isEmpty, reason: folder);
    }
    await tester.runAsync(() async {
      for (final folder in ['drawable', 'drawable-v21']) {
        final png = await PngImage.read('$_res/$folder/background.png');
        expect(
          SplashPngChecks.isSolid(png, _backgroundRgba),
          isTrue,
          reason: folder,
        );
      }
    });
  });

  test('#374 AC-3: Android 12+ uses background and the cat, no branding', () {
    for (final folder in _android12Styles) {
      final problems = SplashChecks.android12Problems(
        _styles(folder),
        AppColors.background,
      );
      expect(problems, isEmpty, reason: folder);
    }
    expect(_hasDrawable('android12splash'), isTrue);
  });

  test('#374 AC-4, AC-5: light and dark system themes look the same', () {
    for (final pair in [_launchStyles, _android12Styles]) {
      final light = SplashChecks.launchTheme(_styles(pair.first));
      final dark = SplashChecks.launchTheme(_styles(pair.last));
      expect(SplashChecks.items(light), isNotEmpty, reason: pair.first);
      expect(SplashChecks.items(dark), SplashChecks.items(light));
    }
  });

  test('#374 AC-4: no launch file paints white', () {
    final launchFiles = {
      for (final path in [..._launchBackgrounds, _storyboard])
        path: SplashChecks.read(path),
      for (final folder in [..._launchStyles, ..._android12Styles])
        folder: SplashChecks.launchTheme(_styles(folder)),
    };
    for (final MapEntry(key: path, value: text) in launchFiles.entries) {
      expect(SplashChecks.whiteIn(text), isEmpty, reason: path);
    }
  });
}
