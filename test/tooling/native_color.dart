import 'package:material_ui/material_ui.dart';

/// Converts a Flutter [Color] to the forms the native platform files use.
abstract final class NativeColor {
  /// 0xRRGGBB, with alpha dropped (the storyboard compares against this).
  static int rgb(Color color) => color.toARGB32() & 0xFFFFFF;

  /// 0xRRGGBBAA, the order `PngImage.rgbaAt` returns. Alpha is kept.
  static int rgba(Color color) {
    final argb = color.toARGB32();
    return (argb << 8 | argb >>> 24) & 0xFFFFFFFF;
  }

  /// Upper-case `#RRGGBB`, the way Android resources, the icon yaml and the
  /// web manifest write it.
  static String hex(Color color) =>
      '#${rgb(color).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
