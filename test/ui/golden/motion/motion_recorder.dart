import 'package:flutter_test/flutter_test.dart';

import 'frame_capture.dart';
import 'motion_frame.dart';

/// Advances the app in small steps and keeps a frame of each.
///
/// A [slowdown] of 5 records five times as many frames, so the preview plays
/// the same motion five times slower.
final class MotionRecorder {
  MotionRecorder(this.tester, {required this.slowdown}) {
    // A higher slowdown would make the step zero, so recording never ends.
    RangeError.checkValueInInterval(
      slowdown,
      1,
      frameShown.inMicroseconds,
      'slowdown',
    );
  }

  /// Browsers play anything shorter than 20 ms far too slowly.
  static const frameShown = Duration(milliseconds: 20);

  final WidgetTester tester;
  final int slowdown;
  final _frames = <MotionFrame>[];

  List<MotionFrame> get frames => List.unmodifiable(_frames);

  /// Runs the app for at least [appTime], adding one frame for each
  /// `frameShown ~/ slowdown`.
  Future<void> record(Duration appTime) async {
    final step = frameShown ~/ slowdown;
    // Starts the animations the last action caused, so they begin at 0.
    await tester.pump();
    for (var elapsed = Duration.zero; elapsed < appTime; elapsed += step) {
      await tester.pump(step);
      await _addFrame(frameShown);
    }
  }

  /// Shows the current frame for [shown]. No app time passes, and [slowdown]
  /// doesn't stretch it.
  Future<void> hold(Duration shown) async {
    if (shown < frameShown) {
      throw ArgumentError.value(
        shown,
        'shown',
        'Must be at least $frameShown, or browsers play it too slowly',
      );
    }
    await _addFrame(shown);
  }

  Future<void> _addFrame(Duration shown) async {
    _frames.add(MotionFrame(await captureFrame(tester), shown: shown));
  }
}
