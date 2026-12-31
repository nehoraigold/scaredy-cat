import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';

/// One state of a status card: a glyph and the words that carry its
/// meaning. A warning draws both in the error color.
class StatusMessage {
  const StatusMessage(this.glyph, this.text, {this.isWarning = false});

  final AppGlyph glyph;
  final String text;
  final bool isWarning;

  // Equal by value, so a status card keeps an unchanged message still even
  // when its owner builds a new instance.
  @override
  bool operator ==(Object other) =>
      other is StatusMessage &&
      other.glyph == glyph &&
      other.text == text &&
      other.isWarning == isWarning;

  @override
  int get hashCode => Object.hash(glyph, text, isWarning);
}
