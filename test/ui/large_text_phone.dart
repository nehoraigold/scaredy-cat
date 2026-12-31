import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _phoneSurface = Size(360, 640);
const _largeTextScale = 2.0;

/// Makes the test view a phone (360×640 unless [surface] is given) with text
/// scaled to 2.0, the largest size `docs/DESIGN.md` promises to support, and
/// undoes it after the test.
void useLargeTextOnPhone(WidgetTester tester, {Size surface = _phoneSurface}) {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = _largeTextScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
