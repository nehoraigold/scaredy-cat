import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_host.dart';
import 'golden_stage.dart';
import 'golden_surface.dart';

/// The only place golden tests are declared (why: #24).
///
/// Renders on a fixed [surface], drives the UI to its state with [pumpState],
/// and compares [subject] (the whole app by default) with [goldenFile],
/// relative to `test/ui/golden/`. Skipped where [rendersGoldens] is false.
void testGolden(
  String description, {
  required String goldenFile,
  required Future<void> Function(WidgetTester tester) pumpState,
  Size surface = goldenSurface,
  Finder? subject,
}) {
  testOnGoldenStage(
    description,
    surface: surface,
    skip: !rendersGoldens(Platform.operatingSystem),
    body: (tester) async {
      await pumpState(tester);
      await expectLater(
        subject ?? find.byType(MaterialApp),
        matchesGoldenFile(goldenFile),
      );
    },
  );
}
