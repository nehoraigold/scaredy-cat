import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../theme/contrast_ratio.dart';
import 'component_harness.dart';

final _text = find.text(NoJumpScaresCard.message.text);

void main() {
  testWidgets('E-7: renders alone as one status card with the copy and a '
      'check glyph, and no action', (tester) async {
    await pumpComponent(tester, const NoJumpScaresCard());

    expect(
      NoJumpScaresCard.message.text,
      'No jump scares. Sit back and enjoy the movie.',
    );
    expect(find.byType(StatusCard), findsOneWidget);
    expect(tester.widget<StatusCard>(find.byType(StatusCard)).action, isNull);
    expect(_text, findsOneWidget);
    expect(
      tester.widget<GlyphIcon>(find.byType(GlyphIcon)).glyph,
      AppGlyph.checkCircle,
    );
    expect(find.bySubtype<ButtonStyleButton>(), findsNothing);
  });

  testWidgets('AC-5: a live region carries the sentence, and the glyph is '
      'excluded from semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const NoJumpScaresCard());

    final liveRegion = find.descendant(
      of: find.byType(NoJumpScaresCard),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && (widget.properties.liveRegion ?? false),
      ),
    );
    expect(liveRegion, findsOneWidget);
    expect(find.descendant(of: liveRegion, matching: _text), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(GlyphIcon),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    expect(
      tester.getSemantics(_text),
      matchesSemantics(
        label: NoJumpScaresCard.message.text,
        isLiveRegion: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('AC-6: the words are onSurface, at least 4.5:1 against the '
      'card', (tester) async {
    await pumpComponent(tester, const NoJumpScaresCard());
    final scheme = appTheme(tester, _text).colorScheme;
    final color = tester.widget<Text>(_text).style!.color!;

    expect(color, scheme.onSurface);
    for (final fill
        in (AppLook.standard.gradients.card as LinearGradient).colors) {
      expect(contrastRatio(color, fill), greaterThanOrEqualTo(4.5));
    }
  });
}
