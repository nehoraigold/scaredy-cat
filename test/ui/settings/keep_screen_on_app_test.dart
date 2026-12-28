import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/keep_screen_on_preference.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';

import '../app_harness.dart';
import '../watch_movie.dart';
import 'keep_screen_on_harness.dart';

const _platforms = {
  'iOS': SettingsPlatform(platform: TargetPlatform.iOS, isWeb: false),
  'Android': SettingsPlatform(platform: TargetPlatform.android, isWeb: false),
  'web': SettingsPlatform(platform: TargetPlatform.android, isWeb: true),
};

void main() {
  testWidgets('E-10: turning it on, then starting a movie, keeps the screen '
      'on', (tester) async {
    final app = AppHarness([playingMovie]);
    await app.preferenceStore.writeBool(
      KeepScreenOnPreference.key,
      value: true,
    );
    await app.pump(tester);
    expect(app.screenWakeLock.calls, isEmpty);

    await app.openMovie(tester, playingMovie.title);
    await watchMovie(tester);

    expect(app.screenWakeLock.calls, [true]);
  });

  testWidgets('AC-6: turning it on during a movie keeps the screen on at '
      'once, and off lets it sleep', (tester) async {
    final app = await openDisplayMotionWhilePlaying(tester);
    expect(app.screenWakeLock.calls, isEmpty);

    await tapKeepScreenOn(tester);
    expect(app.screenWakeLock.calls, [true]);

    await tapKeepScreenOn(tester);
    expect(app.screenWakeLock.calls, [true, false]);
  });

  testWidgets('E-4: a failed save during a movie flips back, lets the screen '
      'sleep and shows the error card', (tester) async {
    final app = await openDisplayMotionWhilePlaying(tester);
    app.preferenceStore.failWrites = true;

    await tapKeepScreenOn(tester);

    expect(keepScreenOnValue(tester), isFalse);
    expect(app.screenWakeLock.calls, [true, false]);
    expect(find.text(SettingsSaveErrorCard.message.text), findsOneWidget);
  });

  testWidgets('E-7: unmounting the app lets a kept-on screen sleep', (
    tester,
  ) async {
    final app = await openDisplayMotionWhilePlaying(tester);
    await tapKeepScreenOn(tester);

    await app.unmount(tester);

    expect(app.screenWakeLock.calls, [true, false]);
  });

  for (final MapEntry(key: name, value: platform) in _platforms.entries) {
    test(
      'E-10: Display & Motion has the During the movie section on $name',
      () {
        final area = DisplayMotionArea.build(platform);

        expect(
          area.sections.map((section) => section.title),
          contains(DisplayMotionArea.duringMovieTitle),
        );
      },
    );
  }
}
