import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../app_harness.dart';
import 'about_screen_harness.dart';

const _fullLines =
    'Version 0.0.1 (1)\nCommit c42f7e4\nBuilt 27 Dec 2026, 08:00 UTC';
const _unknownLines = 'Version unknown\nCommit unknown\nBuild time unknown';

void main() {
  testWidgets('#204 AC-11: a full stamp shows as one centered text, and the '
      'heading and body are unchanged', (tester) async {
    await openAbout(tester, info: mockupBuildInfo);

    final buildInfo = inAbout(find.text(_fullLines));
    expect(buildInfo, findsOneWidget);
    expect(tester.widget<Text>(buildInfo).textAlign, TextAlign.center);
    expect(aboutHeading, findsOneWidget);
    expect(aboutBody, findsOneWidget);
  });

  testWidgets('#204 AC-12: an unknown stamp says unknown on each line', (
    tester,
  ) async {
    await openAbout(tester);

    expect(tester.takeException(), isNull);
    expect(inAbout(find.text(_unknownLines)), findsOneWidget);
  });

  testWidgets('#204 AC-12: ScaredyCatApp shows an unknown stamp by default', (
    tester,
  ) async {
    final app = AppHarness(const []);
    final built = app.build();
    final bare = ScaredyCatApp(
      movieListSources: built.movieListSources,
      createPlaybackClock: built.createPlaybackClock,
      jumpScareAlert: built.jumpScareAlert,
      hapticDevice: built.hapticDevice,
      tapFeedback: built.tapFeedback,
      backgroundWarningPermission: built.backgroundWarningPermission,
      backgroundWarningScheduler: built.backgroundWarningScheduler,
      warningTestSender: built.warningTestSender,
      warningDestination: built.warningDestination,
      createAppVisibility: built.createAppVisibility,
      createAppUse: built.createAppUse,
      createAutoEndTimer: built.createAutoEndTimer,
      preferenceStore: built.preferenceStore,
      screenWakeLock: built.screenWakeLock,
    );

    expect(bare.buildInfo, BuildInfo.unknown);
    await tester.pumpWidget(bare);
    await openAboutFromSettings(tester);
    expect(tester.takeException(), isNull);
    expect(inAbout(find.text(_unknownLines)), findsOneWidget);
  });

  testWidgets('#204 AC-17: a screen reader hears the version, commit and '
      'build time, and Back leaves About for Settings', (tester) async {
    final semantics = tester.ensureSemantics();
    await openAbout(tester, info: mockupBuildInfo);

    final label = tester.getSemantics(aboutBuildInfo(mockupBuildInfo)).label;
    expect(label, contains('Version 0.0.1 (1)'));
    expect(label, contains('Commit c42f7e4'));
    expect(label, contains('Built 27 Dec 2026, 08:00 UTC'));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('#204 AC-18: with reduce motion on, About shows the same '
      'content', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await openAbout(tester, info: mockupBuildInfo);

    expect(tester.takeException(), isNull);
    expect(aboutHeading, findsOneWidget);
    expect(aboutBody, findsOneWidget);
    expect(aboutBuildInfo(mockupBuildInfo), findsOneWidget);
  });
}
