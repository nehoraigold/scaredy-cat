import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/timer/timer_scare_type.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import 'component_harness.dart';

void main() {
  for (final (type, word, spoken) in [
    (JumpScareType.minor, 'Minor', 'Minor scare'),
    (JumpScareType.major, 'Major', 'Major scare'),
  ]) {
    testWidgets('#460 AC-22: $word shows its icon and word, and is heard as '
        '"$spoken" only', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(tester, TimerScareType(type));

      final icon = tester.widget<GlyphIcon>(find.byType(GlyphIcon));
      final colors = appTheme(tester, find.byType(GlyphIcon)).colorScheme;
      expect(
        (icon.glyph, icon.color),
        type == JumpScareType.major
            ? (AppGlyph.scareWarningMajor, colors.error)
            : (AppGlyph.scareWarning, colors.secondary),
      );
      expect(find.text(word), findsOneWidget);
      expect(find.semantics.byLabel(spoken), findsOne);
      expect(find.semantics.byLabel(word), findsNothing);
      semantics.dispose();
    });
  }

  testWidgets('#460 AC-22: an unknown type builds nothing', (tester) async {
    await pumpComponent(tester, const TimerScareType(JumpScareType.unknown));

    expect(find.byType(GlyphIcon), findsNothing);
    expect(find.byType(Text), findsNothing);
    expect(tester.getSize(find.byType(TimerScareType)), Size.zero);
  });

  testWidgets('#108: the word is right beside the icon, centered on it, in '
      'its own style and color', (tester) async {
    await pumpComponent(tester, const TimerScareType(JumpScareType.minor));

    // Row offsets, before FittedBox scales the wide test font down.
    final row = tester.widget<Row>(find.byType(Row));
    expect(row.spacing, AppSpacing.sm);
    expect(
      tester.getRect(find.text('Minor')).center.dy,
      moreOrLessEquals(tester.getRect(find.byType(GlyphIcon)).center.dy),
    );
    final colors = appTheme(tester, find.text('Minor')).colorScheme;
    expect(
      tester.widget<Text>(find.text('Minor')).style,
      AppContentTypography.scareLead.copyWith(color: colors.onSurface),
    );
  });

  for (final textScale in [1.0, 3.0]) {
    testWidgets('#460: at ${textScale}x text the type stays 112×32 and scales '
        'its content down rather than clip', (tester) async {
      await pumpComponent(
        tester,
        const TimerScareType(JumpScareType.major),
        textScale: textScale,
      );

      final box = tester.getRect(find.byType(TimerScareType));
      expect(box.size, const Size(112, 32));
      for (final part in [find.byType(GlyphIcon), find.text('Major')]) {
        final rect = tester.getRect(part);
        expect(box.inflate(0.01).contains(rect.topLeft), isTrue);
        expect(box.inflate(0.01).contains(rect.bottomRight), isTrue);
      }
    });
  }
}
