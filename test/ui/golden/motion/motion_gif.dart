import 'dart:typed_data';

import 'package:image/image.dart';

import 'motion_frame.dart';

const _gifTimeUnit = Duration(milliseconds: 10);

/// [frames] as a GIF that loops forever.
Uint8List encodeMotionGif(List<MotionFrame> frames) {
  checkHasFrames(frames);
  // Dithering makes flat, dark screens both bigger and less accurate.
  final encoder = GifEncoder(dither: DitherKernel.none);
  for (final frame in frames) {
    encoder.addFrame(
      frame.image,
      duration: frame.shown.inMicroseconds ~/ _gifTimeUnit.inMicroseconds,
    );
  }
  return encoder.finish()!;
}
