import 'package:scaredy_cat/ui/components/app_glyph.dart';

/// One state of a status card: a glyph and the words that carry its
/// meaning. A warning draws both in the error color.
class StatusMessage {
  const StatusMessage(this.glyph, this.text, {this.isWarning = false});

  final AppGlyph glyph;
  final String text;
  final bool isWarning;
}
