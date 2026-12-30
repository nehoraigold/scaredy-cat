import 'png_image.dart';

/// Checks on the splash source and background PNGs. Each returns the
/// image's problems, so a test can also feed it a broken image (why: #374).
abstract final class SplashPngChecks {
  /// A [size]-pixel square cat on a transparent background, opaque somewhere
  /// in its central third.
  static List<String> sourceProblems(PngImage png, int size) => [
    if (png.width != size || png.height != size)
      'is ${png.width}x${png.height}, not ${size}x$size',
    if (_corners(png).any((alpha) => alpha != 0)) 'a corner is not transparent',
    if (!_opaqueInCentralThird(png)) 'no opaque cat in the centre',
  ];

  /// Whether any pixel with some opacity lies outside the central circle of
  /// [diameter] pixels, which Android 12+ masks the icon to.
  static bool paintsOutsideCircle(PngImage png, int diameter) {
    final center = (png.width - 1) / 2;
    final radius = diameter / 2;
    for (var y = 0; y < png.height; y++) {
      for (var x = 0; x < png.width; x++) {
        final dx = x - center;
        final dy = y - center;
        final outside = dx * dx + dy * dy > radius * radius;
        if (outside && png.alphaAt(x, y) != 0) return true;
      }
    }
    return false;
  }

  /// Whether every pixel is the opaque color [rgba] (0xRRGGBBAA).
  static bool isSolid(PngImage png, int rgba) {
    for (var y = 0; y < png.height; y++) {
      for (var x = 0; x < png.width; x++) {
        if (png.rgbaAt(x, y) != rgba) return false;
      }
    }
    return true;
  }

  static List<int> _corners(PngImage png) => [
    png.alphaAt(0, 0),
    png.alphaAt(png.width - 1, 0),
    png.alphaAt(0, png.height - 1),
    png.alphaAt(png.width - 1, png.height - 1),
  ];

  static bool _opaqueInCentralThird(PngImage png) {
    final third = png.width ~/ 3;
    for (var y = third; y < png.height - third; y++) {
      for (var x = third; x < png.width - third; x++) {
        if (png.alphaAt(x, y) == 0xFF) return true;
      }
    }
    return false;
  }
}
