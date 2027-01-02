import 'package:image/image.dart';

/// One still of a recorded motion, and how long a preview shows it.
final class MotionFrame {
  const MotionFrame(this.image, {required this.shown});

  final Image image;
  final Duration shown;
}

/// Fails when there is nothing to encode, so no encoder writes a broken file.
void checkHasFrames(List<MotionFrame> frames) {
  if (frames.isEmpty) {
    throw ArgumentError.value(frames, 'frames', 'No motion was recorded');
  }
}
