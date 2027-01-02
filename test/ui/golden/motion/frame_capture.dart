import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart';

/// The whole view as last painted, with any open sheet or dialog.
///
/// Expects the golden stage's pixel ratio of 1, where logical and image
/// pixels are the same.
Future<Image> captureFrame(WidgetTester tester) async {
  final renderView = tester.binding.renderViews.single;
  final layer = renderView.debugLayer! as OffsetLayer;
  final image = await tester.runAsync(
    () => _readPixels(layer, Offset.zero & renderView.size),
  );
  return image!;
}

Future<Image> _readPixels(OffsetLayer layer, Rect bounds) async {
  final picture = await layer.toImage(bounds);
  try {
    final pixels = await picture.toByteData();
    return Image.fromBytes(
      width: picture.width,
      height: picture.height,
      bytes: pixels!.buffer,
      numChannels: 4,
    );
  } finally {
    picture.dispose();
  }
}
