import 'dart:math';

import 'package:flutter/widgets.dart';

/// The paths behind the skip arrows' `AppGlyph`s, measured from the mockups.
/// Kept apart from `GlyphPaths` so each file stays small.
abstract final class SkipGlyphPaths {
  static const Size viewBox = Size.square(64);

  static const _twelveOClock = -pi / 2;
  static const _sweep = 313 * pi / 180;

  static final _circle = Rect.fromCircle(
    center: const Offset(32, 34),
    radius: 25,
  );

  static final _mirrored = Matrix4.diagonal3Values(-1, 1, 1)
    ..setTranslationRaw(viewBox.width, 0, 0);

  /// An arc clockwise from 12 o'clock that stops short of a full circle, with
  /// an arrowhead at its start that points counterclockwise.
  static Path back() => Path()
    ..addArc(_circle, _twelveOClock, _sweep)
    ..moveTo(37, 2.5)
    ..lineTo(30, 9)
    ..lineTo(37, 15.5);

  /// [back] mirrored left to right.
  static Path forward() => back().transform(_mirrored.storage);
}
