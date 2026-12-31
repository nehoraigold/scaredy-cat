import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/text/longest_word_fit.dart';

/// Text that shrinks until its longest word fits on one line, so wrapping
/// never breaks inside a word.
class WholeWordText extends StatelessWidget {
  const WholeWordText(
    this.text, {
    this.style,
    this.textAlign,
    this.maxLines,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// Null lets the text wrap freely. Otherwise the last line ends in an
  /// ellipsis.
  final int? maxLines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textScaler: _scalerFor(context, constraints.maxWidth),
    ),
  );

  TextScaler _scalerFor(BuildContext context, double maxWidth) {
    final fit = LongestWordFit(
      style: DefaultTextStyle.of(context).style.merge(style),
      textDirection: Directionality.of(context),
    );
    return fit.scalerFor(text, MediaQuery.textScalerOf(context), maxWidth);
  }
}
