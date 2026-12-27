import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../screens/movies_screen_harness.dart';
import 'tab_state_harness.dart';

const _homeIndicator = 34.0;
const _iosRest = 26.0;
final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);

Future<void> _pumpPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  fakeSystemInsets(tester, homeIndicator: _homeIndicator);
  await AppHarness(SampleMovies.two).pump(tester);
}

/// The space the shell leaves under its bottom bar, whatever bar it shows.
double _barInset(WidgetTester tester) {
  final padding = tester.widget<Padding>(
    find
        .descendant(
          of: find.byType(BackdropGroup),
          matching: find.byType(Padding),
        )
        .first,
  );
  return (padding.padding as EdgeInsets).bottom;
}

/// Moves the keyboard through [heights], one frame each, and returns the
/// bar's inset after each frame.
Future<List<double>> _slideKeyboard(
  WidgetTester tester,
  List<double> heights,
) async {
  final insets = <double>[];
  for (final keyboard in heights) {
    fakeSystemInsets(tester, homeIndicator: _homeIndicator, keyboard: keyboard);
    await tester.pump();
    insets.add(_barInset(tester));
  }
  return insets;
}

void main() {
  testWidgets('AC-6: as the keyboard closes frame by frame, the bar never '
      'drops below 26 or jumps more than the keyboard moved', (tester) async {
    const heights = <double>[300, 150, 40, 9, 0];
    await _pumpPhone(tester);
    await openSearch(tester);

    final insets = await _slideKeyboard(tester, heights);

    expect(insets, [308, 158, 48, _iosRest, _iosRest]);
    for (var i = 1; i < insets.length; i++) {
      final step = heights[i - 1] - heights[i];
      expect(insets[i - 1] - insets[i], inInclusiveRange(0, step));
    }
  }, variant: _ios);

  testWidgets('E-5: opening and closing search twice quickly keeps the bar '
      'at or above its resting gap', (tester) async {
    await _pumpPhone(tester);

    for (var round = 0; round < 2; round++) {
      await openSearch(tester);
      final rising = await _slideKeyboard(tester, [0, 100, 300]);
      await tester.tap(find.bySemanticsLabel('Close search'));
      final falling = await _slideKeyboard(tester, [300, 100, 9, 0]);
      await tester.pumpAndSettle();
      expect([...rising, ...falling], everyElement(greaterThanOrEqualTo(26)));
    }
    expect(tester.takeException(), isNull);
  }, variant: _ios);

  testWidgets('E-6: with no system inset the tab bar rests 12 above the '
      'edge on every tab', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await AppHarness(SampleMovies.two).pump(tester);

    for (final tab in ['Movies', 'Settings', 'About']) {
      await tapTab(tester, tab);
      expect(640 - tester.getBottomLeft(find.byType(GlassTabBar)).dy, 12);
    }
  }, variant: _ios);
}
