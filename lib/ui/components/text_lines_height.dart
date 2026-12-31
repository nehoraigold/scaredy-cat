import 'package:material_ui/material_ui.dart';

/// The height of [lines] lines of a `Text` in [style] at the user's text size.
/// Measured, because Flutter rounds each line, so a computed height can come
/// out short.
double textLinesHeight(
  BuildContext context,
  TextStyle style, {
  required int lines,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: List.filled(lines, ' ').join('\n'),
      style: _resolved(context, style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

// The style a `Text` here would draw with, line spacing setting included.
TextStyle _resolved(BuildContext context, TextStyle style) =>
    DefaultTextStyle.of(context).style
        .merge(style)
        .copyWith(
          height: MediaQuery.maybeLineHeightScaleFactorOverrideOf(context),
        );
