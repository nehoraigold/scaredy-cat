import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

import '../architecture/source_file.dart';
import 'native_color.dart';
import 'png_image.dart';
import 'splash_checks.dart';
import 'splash_png_checks.dart';

const _config = 'tool/splash/flutter_native_splash.yaml';
const _rule =
    'The launch splash is native only, generated from tool/splash/ with '
    'flutter_native_splash (never a runtime dependency, never edited by '
    'hand), and its colour is checked against AppColors.background by a test '
    '(why: #374).';

/// The config without its header comment, which names the options it
/// leaves out.
String _settings() =>
    SplashChecks.read(_config)
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('#'))
        .join('\n');

void main() {
  test('#374 AC-6: nothing keeps the splash up past the first frame', () {
    final pubspec = SplashChecks.read('pubspec.yaml');
    final callers = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.source.contains('FlutterNativeSplash') ||
            file.source.contains('flutter_native_splash'))
          file.libPath,
    ];

    expect(pubspec, isNot(contains('flutter_native_splash')));
    expect(callers, isEmpty);
    expect(
      SplashChecks.read('web/index.html').toLowerCase(),
      isNot(contains('splash')),
    );
  });

  testWidgets('#374 AC-8: the source PNGs are transparent and safe', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final splash = await PngImage.read('tool/splash/splash.png');
      final android12 = await PngImage.read('tool/splash/splash_android12.png');

      expect(SplashPngChecks.sourceProblems(splash, 672), isEmpty);
      expect(SplashPngChecks.sourceProblems(android12, 1152), isEmpty);
      expect(SplashPngChecks.paintsOutsideCircle(android12, 768), isFalse);
    });
  });

  test('#374 AC-9: the config sets background, both images and no web', () {
    final settings = _settings();
    final color = 'color: "${NativeColor.hex(AppColors.background)}"';

    expect(RegExp(RegExp.escape(color)).allMatches(settings), hasLength(2));
    expect(settings, contains('image: tool/splash/splash.png'));
    expect(settings, contains('image: tool/splash/splash_android12.png'));
    expect(settings, contains('web: false'));
    for (final option in ['color_dark', 'image_dark', 'branding']) {
      expect(settings, isNot(contains(option)));
    }
    final header = SplashChecks.read(_config);
    expect(header, contains('flutter_native_splash:create'));
    expect(header, contains('flutter_native_splash:2.4.8'));
  });

  test('#374 AC-9: the token, DESIGN.md and ARCHITECTURE.md name it', () {
    expect(
      SplashChecks.read('lib/ui/theme/app_colors.dart'),
      contains('The native launch splash (`tool/splash/`) repeats this value'),
    );
    expect(SplashChecks.read('docs/DESIGN.md'), contains('**Launch splash:**'));
    expect(SplashChecks.read('docs/ARCHITECTURE.md'), contains(_rule));
  });
}
