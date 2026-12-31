import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pixels painted now around [target], up to its nearest repaint
/// boundary. Any highlight changes them, whatever draws it.
Future<Uint8List> paintedPixels(WidgetTester tester, Finder target) async {
  final element = tester.element(target);
  final pixels = await tester.runAsync(() async {
    final image = await captureImage(element);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return pixels!;
}

/// Whether [target] still looks exactly as it did in [before].
Future<bool> looksLike(
  WidgetTester tester,
  Finder target,
  Uint8List before,
) async => listEquals(await paintedPixels(tester, target), before);

/// Holds a touch at [position] until any pressed state has fully shown.
///
/// Inside a scroll view a press shows only after [kPressTimeout].
Future<TestGesture> holdAt(WidgetTester tester, Offset position) async {
  final press = await tester.startGesture(position);
  await tester.pump(kPressTimeout);
  await tester.pumpAndSettle();
  return press;
}

/// Lifts [press] and settles.
Future<void> release(WidgetTester tester, TestGesture press) async {
  await press.up();
  await tester.pumpAndSettle();
}
