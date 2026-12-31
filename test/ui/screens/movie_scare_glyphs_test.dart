import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';

import 'movie_page_harness.dart';

/// The scare icon at the start of the row that reads [type].
GlyphIcon _iconBeside(WidgetTester tester, String type) => tester
    .widgetList<GlyphIcon>(
      find.descendant(
        of: find.widgetWithText(JumpScareTile, type),
        matching: find.byType(GlyphIcon),
      ),
    )
    .first;

void main() {
  for (final spoilerFree in [false, true]) {
    testWidgets('#108 AC-29: ${spoilerFree ? 'on' : 'off'}, each row shows '
        'its type\'s icon beside its word, and reads as before', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openMoviePage(tester, mixedMovie, spoilerFree: spoilerFree);
      if (spoilerFree) await tapListHeader(tester);
      final colors = Theme.of(tester.element(scareRows.first)).colorScheme;

      for (final (type, glyph, color) in [
        ('Major', AppGlyph.scareWarningMajor, colors.error),
        ('Minor', AppGlyph.scareWarning, colors.secondary),
        ('Unknown', AppGlyph.scareWarning, colors.onSurfaceVariant),
      ]) {
        final icon = _iconBeside(tester, type);
        expect((icon.glyph, icon.color), (glyph, color), reason: type);
      }
      for (final row in mixedRowsWithTimes) {
        final label = spoilerFree ? row.first : row.join(', ');
        expect(find.semantics.byLabel(label), findsOne);
      }
      expect(
        find.semantics.byLabel(RegExp('(Major|Minor) scare')),
        findsNothing,
      );
      semantics.dispose();
    });
  }
}
