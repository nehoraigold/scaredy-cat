import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'png_image.dart';
import 'splash_png_checks.dart';

/// A [size]-pixel transparent PNG with an opaque [square] painted on it,
/// written to a temp file and read back.
Future<PngImage> _png(int size, ui.Rect square) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder)
      .drawRect(square, ui.Paint()..color = const ui.Color(0xFF9042F5));
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final folder = Directory.systemTemp.createTempSync('splash_png');
  addTearDown(() => folder.deleteSync(recursive: true));
  final file = File('${folder.path}/image.png')
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
  return PngImage.read(file.path);
}

ui.Rect _centered(int size, double side) => ui.Rect.fromCenter(
  center: ui.Offset(size / 2, size / 2),
  width: side,
  height: side,
);

/// Each PNG check run on a deliberately broken image (why: #374 E-2).
void main() {
  testWidgets('#374 E-2: a good source passes and a wrong size fails', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final good = await _png(96, _centered(96, 48));

      expect(SplashPngChecks.sourceProblems(good, 96), isEmpty);
      expect(SplashPngChecks.sourceProblems(good, 672), isNotEmpty);
    });
  });

  testWidgets('#374 E-2: an opaque corner or an empty centre fails', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final filled = await _png(96, _centered(96, 96));
      final empty = await _png(96, const ui.Rect.fromLTWH(30, 0, 4, 4));

      expect(SplashPngChecks.sourceProblems(filled, 96), [
        'a corner is not transparent',
      ]);
      expect(SplashPngChecks.sourceProblems(empty, 96), [
        'no opaque cat in the centre',
      ]);
    });
  });

  testWidgets('#374 E-2: a cat outside the Android 12 circle fails', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final inside = await _png(120, _centered(120, 50));
      final outside = await _png(120, _centered(120, 90));

      expect(SplashPngChecks.paintsOutsideCircle(inside, 80), isFalse);
      expect(SplashPngChecks.paintsOutsideCircle(outside, 80), isTrue);
    });
  });

  testWidgets('#374 E-2: a background with another colour fails', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final violet = await _png(4, _centered(4, 4));

      expect(SplashPngChecks.isSolid(violet, 0x9042F5FF), isTrue);
      expect(SplashPngChecks.isSolid(violet, 0x08060CFF), isFalse);
    });
  });
}
