import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/expand_chevron.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_row.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';

/// Finds and measures the parts of the one scare row that shows [type].
class ScareRowProbe {
  ScareRowProbe(this._tester, this.type);

  final WidgetTester _tester;
  final String type;

  Finder get tile => find.widgetWithText(JumpScareTile, type);
  Finder get typeText => text(type);

  Finder text(String data) => _inTile(find.text(data));

  Rect get tileRect => _tester.getRect(tile);

  /// The part that always shows: the whole tile while it's collapsed.
  Rect get rowRect => _tester.getRect(_inTile(find.byType(JumpScareRow)));
  Rect get glyphRect => _tester.getRect(_inTile(find.byType(GlyphIcon)).first);
  Rect get typeRect => _tester.getRect(typeText);
  Rect get chevronRect => _tester.getRect(_inTile(find.byType(ExpandChevron)));

  Rect rectOf(String data) => _tester.getRect(text(data));

  /// The space between the row's top edge and its type.
  double get topGap => typeRect.top - rowRect.top;

  /// The space between [lowestText] and the row's bottom edge.
  double bottomGapUnder(String lowestText) =>
      rowRect.bottom - rectOf(lowestText).bottom;

  TextStyle styleOf(String data) => _tester.widget<Text>(text(data)).style!;

  Finder _inTile(Finder matching) =>
      find.descendant(of: tile, matching: matching);
}
