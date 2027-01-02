import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart';

import 'motion_frame.dart';

/// A GIF as Flutter's own decoder plays it, so a mistake in the encoder isn't
/// hidden by the same package reading it back.
final class DecodedGif {
  const DecodedGif._(this.frames, {required this.loopsForever});

  final List<MotionFrame> frames;
  final bool loopsForever;

  static Future<DecodedGif> of(WidgetTester tester, Uint8List bytes) async =>
      (await tester.runAsync(() => _decode(bytes)))!;

  static Future<DecodedGif> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final gif = DecodedGif._([
      for (var index = 0; index < codec.frameCount; index++)
        await _nextFrame(codec),
    ], loopsForever: codec.repetitionCount == -1);
    codec.dispose();
    return gif;
  }

  static Future<MotionFrame> _nextFrame(ui.Codec codec) async {
    final frame = await codec.getNextFrame();
    final pixels = await frame.image.toByteData();
    final image = Image.fromBytes(
      width: frame.image.width,
      height: frame.image.height,
      bytes: pixels!.buffer,
      numChannels: 4,
    );
    frame.image.dispose();
    return MotionFrame(image, shown: frame.duration);
  }
}
