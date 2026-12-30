import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

import 'ios_launch_screen_checks.dart';
import 'splash_checks.dart';

const _res = 'android/app/src/main/res';
const _background = AppColors.background;
const _wrong = Color(0xFF08090D);

/// Each check run on the real file with one thing broken in memory, so a
/// check that can't fail is caught (why: #374 E-2).
void main() {
  final launchBackground = SplashChecks.read(
    '$_res/drawable/launch_background.xml',
  );
  final styles = SplashChecks.read('$_res/values/styles.xml');
  final android12 = SplashChecks.read('$_res/values-v31/styles.xml');
  final storyboard = SplashChecks.read(
    'ios/Runner/Base.lproj/LaunchScreen.storyboard',
  );

  List<String> android12With(String extraItem) =>
      SplashChecks.android12Problems(
        android12.replaceFirst('</style>', '$extraItem</style>'),
        _background,
      );

  test('#374 E-2: launch_background.xml fails white or no cat', () {
    final white = launchBackground.replaceFirst(
      '<item>',
      '<item android:drawable="@android:color/white" />\n<item>',
    );
    final noCat = launchBackground.replaceFirst('@drawable/splash', '');

    expect(SplashChecks.launchBackgroundProblems(white), isNotEmpty);
    expect(SplashChecks.launchBackgroundProblems(noCat), isNotEmpty);
  });

  test('#374 E-2: LaunchTheme fails without the launch drawable', () {
    final broken = styles.replaceFirst(
      '@drawable/launch_background',
      '?android:colorBackground',
    );

    expect(SplashChecks.launchThemeProblems(broken), isNotEmpty);
    expect(SplashChecks.launchThemeProblems(''), isNotEmpty);
  });

  test('#374 E-2: the Android 12 theme fails branding or a wrong colour', () {
    const branding =
        '<item name="android:windowSplashScreenBrandingImage">@drawable/b'
        '</item>';
    const iconBackground =
        '<item name="android:windowSplashScreenIconBackgroundColor">#000000'
        '</item>';

    expect(android12With(branding), isNotEmpty);
    expect(android12With(iconBackground), isNotEmpty);
    expect(SplashChecks.android12Problems(android12, _wrong), isNotEmpty);
    expect(
      SplashChecks.android12Problems(
        android12.replaceAll('android12splash', 'other'),
        _background,
      ),
      isNotEmpty,
    );
  });

  test('#374 E-2: the storyboard fails white, a wrong colour or no fill', () {
    final white = storyboard.replaceFirst(
      RegExp(r'red="[\d.]+" green="[\d.]+" blue="[\d.]+"'),
      'red="1" green="1" blue="1"',
    );
    final noFill = storyboard.replaceAll('image="LaunchBackground"', '');
    final scaled = storyboard.replaceFirst(
      'contentMode="center" image="LaunchImage"',
      'contentMode="scaleAspectFill" image="LaunchImage"',
    );

    for (final broken in [white, noFill, scaled]) {
      final problems = IosLaunchScreenChecks.storyboardProblems(
        broken,
        _background,
      );
      expect(problems, isNotEmpty);
    }
    expect(
      IosLaunchScreenChecks.storyboardProblems(storyboard, _wrong),
      isNotEmpty,
    );
  });

  test('#374 E-2: an image set fails a missing scale or file', () {
    const contents =
        '{"images": [{"filename": "a.png", "scale": "1x"}, '
        '{"filename": "b.png", "scale": "2x"}, {"scale": "3x"}]}';

    expect(IosLaunchScreenChecks.imageSetProblems(contents, (_) => true), [
      'no 3x image',
    ]);
    expect(
      IosLaunchScreenChecks.imageSetProblems(contents, (name) => false),
      hasLength(3),
    );
  });

  test('#374 E-3: a missing file fails with its path', () {
    expect(
      () => SplashChecks.read('$_res/values-v31/missing.xml'),
      throwsA(
        isA<TestFailure>().having(
          (failure) => failure.message,
          'message',
          contains('values-v31/missing.xml'),
        ),
      ),
    );
  });
}
