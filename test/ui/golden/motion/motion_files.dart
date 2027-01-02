import 'package:flutter_test/flutter_test.dart';

import 'motion_frame.dart';
import 'motion_frame_sheet.dart';
import 'motion_gif.dart';

/// Where a recorded motion is written: a GIF, and a sheet of its frames
/// beside it. Paths are relative to the folder of the running test.
final class MotionFiles {
  MotionFiles(String gifFile)
    : _gif = Uri.parse(gifFile),
      _frameSheet = Uri.parse(_besideGif(gifFile));

  static const _gifExtension = '.gif';
  static const _frameSheetEnding = '_frames.png';

  final Uri _gif;
  final Uri _frameSheet;

  static String _besideGif(String gifFile) {
    if (!gifFile.endsWith(_gifExtension)) {
      throw ArgumentError.value(gifFile, 'gifFile', 'Must end in .gif');
    }
    final name = gifFile.substring(0, gifFile.length - _gifExtension.length);
    return '$name$_frameSheetEnding';
  }

  /// Encodes both files before writing either, so a failure leaves none.
  Future<void> write(WidgetTester tester, List<MotionFrame> frames) async {
    final gif = encodeMotionGif(frames);
    final frameSheet = encodeFrameSheet(frames);
    await tester.runAsync(() async {
      await goldenFileComparator.update(_gif, gif);
      await goldenFileComparator.update(_frameSheet, frameSheet);
    });
  }
}
