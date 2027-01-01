import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

import '../navigation/now_playing_harness.dart';
import '../navigation/now_playing_slot_motion_harness.dart';
import 'about_fade_harness.dart';
import 'about_screen_harness.dart';

const _phone = Size(360, 640);
const _smallPhone = Size(320, 568);
const _largePhone = Size(390, 844);

void main() {
  testWidgets('#537 AC-1: with nothing playing, the fade is only the bottom '
      'inset, below the build info', (tester) async {
    aboutPhone(tester, _largePhone);
    await openAbout(tester, info: mockupBuildInfo);

    expectAboutFits(tester);
    expectBuildInfoAboveInset(tester);
  });

  testWidgets('#537 AC-2: while a movie plays, the fade is only the bar area, '
      'below the build info', (tester) async {
    aboutPhone(tester, _largePhone);
    await openAboutWithBar(tester);

    expectAboutFits(tester);
    expectBuildInfoAboveBar(tester);
  });

  testWidgets('#537 AC-3: the same while the movie is paused', (tester) async {
    aboutPhone(tester, _largePhone);
    await playThenLeave(tester, buildInfo: mockupBuildInfo);
    playbackOf(tester).pause();
    await openAboutFromSettings(tester);

    expect(inAbout(find.text('Paused')), findsOneWidget);
    expectAboutFits(tester);
    expectBuildInfoAboveBar(tester);
  });

  testWidgets('#537 AC-3: the same once the movie has finished', (
    tester,
  ) async {
    aboutPhone(tester, _largePhone);
    final app = await playThenLeave(tester, buildInfo: mockupBuildInfo);
    app.clock.tickAt(nowPlayingMovie.runtime!);
    await openAboutFromSettings(tester);

    expect(inAbout(find.text('The movie is over')), findsOneWidget);
    expectAboutFits(tester);
    expectBuildInfoAboveBar(tester);
  });

  testWidgets('#537 AC-4: on a small phone, at the end, the build info is '
      'clear of the fade', (tester) async {
    aboutPhone(tester, _smallPhone);
    await openAboutWithBar(tester);
    await scrollAboutToEnd(tester);

    expectBuildInfoAboveBar(tester);
  });

  testWidgets('#537 AC-6: at 2x text with nothing playing, at the end, the '
      'fade is only the bottom inset', (tester) async {
    aboutPhone(tester, _phone, textScale: 2);
    await openAbout(tester, info: mockupBuildInfo);
    await scrollAboutToEnd(tester);

    expectBuildInfoAboveInset(tester);
  });

  testWidgets('#537 E-2: when the session ends, the fade shrinks with the '
      'leaving bar', (tester) async {
    aboutPhone(tester, _largePhone);
    final app = await openAboutWithBar(tester);
    expectAboutFits(tester);
    expectBuildInfoAboveBar(tester);

    await endSession(tester, app);
    await tester.pumpAndSettle();

    expectBuildInfoAboveInset(tester);
  });

  testWidgets('#537 E-3: when the text grows while About is open, the fade '
      'follows the taller bar', (tester) async {
    aboutPhone(tester, _largePhone);
    await openAboutWithBar(tester);
    expectAboutFits(tester);
    final barAreaAt1x = aboutBarArea(tester);

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    await scrollAboutToEnd(tester);

    expect(aboutBarArea(tester), greaterThan(barAreaAt1x));
    expectBuildInfoAboveBar(tester);
  });

  testWidgets('#537 E-4: an unknown build is clear of the fade too', (
    tester,
  ) async {
    aboutPhone(tester, _smallPhone);
    await openAboutWithBar(tester, info: BuildInfo.unknown);
    await scrollAboutToEnd(tester);

    expectBuildInfoAboveBar(tester, info: BuildInfo.unknown);
  });
}
