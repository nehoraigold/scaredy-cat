import 'package:flutter/painting.dart';

/// Finds the text scale at which a text's longest word fits on one line, so
/// wrapping never has to break inside a word.
final class LongestWordFit {
  const LongestWordFit({
    required this.style,
    required this.textDirection,
    this.maxShrinks = 5,
    this.shrinkMargin = 0.98,
  });

  /// The fully resolved style, with a font size.
  final TextStyle style;
  final TextDirection textDirection;

  /// Glyph widths don't shrink exactly in step with the font size (hinting
  /// rounds them), so the width is measured again after each shrink.
  final int maxShrinks;

  /// Aims a little under the width, so that rounding lands inside it.
  final double shrinkMargin;

  /// [userScaler] if the longest word already fits in [maxWidth], otherwise
  /// a smaller linear scaler.
  TextScaler scalerFor(String text, TextScaler userScaler, double maxWidth) {
    final fontSize = style.fontSize!;
    var scaler = userScaler;
    for (var attempt = 0; attempt < maxShrinks; attempt++) {
      final widest = _widestWordWidth(text, scaler);
      if (widest <= maxWidth) return scaler;
      final factor = scaler.scale(fontSize) / fontSize;
      scaler = TextScaler.linear(factor * maxWidth / widest * shrinkMargin);
    }
    return scaler;
  }

  double _widestWordWidth(String text, TextScaler scaler) {
    final painter = TextPainter(
      textDirection: textDirection,
      textScaler: scaler,
    );
    var widest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      painter
        ..text = TextSpan(text: word, style: style)
        ..layout();
      if (painter.width > widest) widest = painter.width;
    }
    painter.dispose();
    return widest;
  }
}
