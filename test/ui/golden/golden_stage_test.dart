import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_stage.dart';
import 'golden_surface.dart';

late Size _defaultSize;
late double _defaultRatio;

// The tests run in order: the last one checks the teardown of the one before.
void main() {
  testWidgets('AC-21: a test before the stage sees the default view', (
    tester,
  ) async {
    _defaultSize = tester.view.physicalSize;
    _defaultRatio = tester.view.devicePixelRatio;

    expect(_defaultSize, isNot(goldenSurface));
    expect(WidgetsApp.debugAllowBannerOverride, isTrue);
  });

  testOnGoldenStage(
    'AC-21: the stage has its own surface and no debug banner',
    surface: const Size(360, 120),
    body: (tester) async {
      expect(tester.view.physicalSize, const Size(360, 120));
      expect(tester.view.devicePixelRatio, goldenPixelRatio);
      expect(WidgetsApp.debugAllowBannerOverride, isFalse);
    },
  );

  testWidgets('AC-21: a test after the stage sees the default view again', (
    tester,
  ) async {
    expect(tester.view.physicalSize, _defaultSize);
    expect(tester.view.devicePixelRatio, _defaultRatio);
    expect(WidgetsApp.debugAllowBannerOverride, isTrue);
  });
}
