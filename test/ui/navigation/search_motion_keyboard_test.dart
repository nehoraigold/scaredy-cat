import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../pump_each_frame.dart';
import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'search_motion_harness.dart';

const _opening = <double>[0, 40, 150, 300];
const _closing = <double>[300, 150, 40, 9, 0];

/// The bar's distance from the bottom edge for each height of the keyboard.
typedef _Insets = Map<double, double>;

final _iosInsets = <double, double>{0: 26, 9: 26, 40: 48, 150: 158, 300: 308};
final _androidInsets = <double, double>{
  0: 12,
  9: 17,
  40: 48,
  150: 158,
  300: 308,
};

void main() {
  /// Moves the keyboard through [heights], one a frame, and checks that the
  /// bar follows it in the same frame.
  Future<void> moveKeyboard(
    WidgetTester tester,
    List<double> heights, {
    required _Insets insets,
    required double homeIndicator,
  }) async {
    for (final keyboard in heights) {
      fakeSystemInsets(
        tester,
        homeIndicator: homeIndicator,
        keyboard: keyboard,
      );
      await tester.pump(oneFrame);
      final button = tester.getRect(searchButton);
      expect(button.bottom, 640 - insets[keyboard]!, reason: '$keyboard');
      if (nowPlayingBar.evaluate().isEmpty) continue;
      final nowPlaying = find.descendant(
        of: nowPlayingBar,
        matching: find.byType(GlassSurface),
      );
      expect(
        tester.getRect(nowPlaying).bottom,
        button.top - AppSpacing.dockGap,
      );
    }
  }

  void testKeyboard(
    String description,
    Future<void> Function(WidgetTester) pumpApp, {
    required TargetPlatform platform,
    required _Insets insets,
    required double homeIndicator,
  }) {
    testWidgets(description, (tester) async {
      usePhone(tester);
      fakeSystemInsets(tester, homeIndicator: homeIndicator);
      await pumpApp(tester);
      await tester.pumpAndSettle();
      Future<void> move(List<double> heights) => moveKeyboard(
        tester,
        heights,
        insets: insets,
        homeIndicator: homeIndicator,
      );

      await tapSearchButton(tester);
      await move(_opening);
      await tester.pumpAndSettle();
      await tapSearchButton(tester);
      await move(_closing);
      await tester.pumpAndSettle();

      expect(tester.getRect(searchButton).bottom, 640 - insets[0]!);
    }, variant: TargetPlatformVariant.only(platform));
  }

  closedBars.forEach((name, pumpApp) {
    testKeyboard(
      '#546 AC-8: on iOS, with $name, the bar follows the keyboard frame by '
      'frame and never dips',
      pumpApp,
      platform: TargetPlatform.iOS,
      insets: _iosInsets,
      homeIndicator: 34,
    );

    testKeyboard(
      '#546 AC-9: on Android, with $name, the bar follows the keyboard frame '
      'by frame and never dips',
      pumpApp,
      platform: TargetPlatform.android,
      insets: _androidInsets,
      homeIndicator: 0,
    );
  });

  testWidgets('#546 AC-15: focus and the keyboard come and go in the first '
      'frame of each change', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await tapSearchButton(tester);
    expect(searchFieldFocused(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.pumpAndSettle();

    await tapSearchButton(tester);
    expect(searchFieldFocused(tester), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
