import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../golden_stage.dart';
import '../golden_surface.dart';
import 'motion_files.dart';
import 'motion_recorder.dart';

/// The only way motion previews are recorded (why: #574).
///
/// Records what [act] does to the UI that [pumpState] set up, and writes
/// [gifFile] plus a `_frames.png` sheet beside it. Paths are relative to the
/// folder of the calling test, like testGolden's goldenFile. It compares
/// nothing, so it runs on every platform.
void testMotion(
  String description, {
  required String gifFile,
  required Future<void> Function(WidgetTester tester) pumpState,
  required Future<void> Function(MotionRecorder motion) act,
  int slowdown = 1,
  Size surface = goldenSurface,
}) {
  testOnGoldenStage(
    description,
    surface: surface,
    body: (tester) => recordMotion(
      tester,
      gifFile: gifFile,
      pumpState: pumpState,
      act: act,
      slowdown: slowdown,
    ),
  );
}

/// What a [testMotion] test runs, apart so its failures can be tested.
@visibleForTesting
Future<void> recordMotion(
  WidgetTester tester, {
  required String gifFile,
  required Future<void> Function(WidgetTester tester) pumpState,
  required Future<void> Function(MotionRecorder motion) act,
  int slowdown = 1,
}) async {
  final files = MotionFiles(gifFile);
  final motion = MotionRecorder(tester, slowdown: slowdown);
  await pumpState(tester);
  await act(motion);
  await files.write(tester, motion.frames);
}
