import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_surface.dart';
import 'precache_logos.dart';

/// Declares a widget test whose UI renders like the shipped app: on a fixed
/// [surface], with no debug banner and with every logo loaded.
void testOnGoldenStage(
  String description, {
  required Future<void> Function(WidgetTester tester) body,
  Size surface = goldenSurface,
  bool skip = false,
}) {
  testWidgets(description, skip: skip, (tester) async {
    useGoldenSurface(tester, surface: surface);
    _hideDebugBanner();
    await precacheLogos(tester);
    await body(tester);
  });
}

/// The real app shows the banner in debug builds, but release users never
/// see it, so it has no place in an image of the app.
void _hideDebugBanner() {
  WidgetsApp.debugAllowBannerOverride = false;
  addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
}
