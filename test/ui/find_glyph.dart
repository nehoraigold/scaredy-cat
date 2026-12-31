import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';

/// Finds each [GlyphIcon] that draws [glyph].
Finder findGlyph(AppGlyph glyph) => find.byWidgetPredicate(
  (widget) => widget is GlyphIcon && widget.glyph == glyph,
  description: 'GlyphIcon($glyph)',
);
