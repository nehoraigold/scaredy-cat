import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../find_glyph.dart';
import '../record_platform_messages.dart';
import 'component_harness.dart';

const _label = 'Search movies';

void main() {
  testWidgets('AC-32: a round dock-sized glass button, 48 dp or more, with '
      'a white glyph', (tester) async {
    await pumpComponent(
      tester,
      GlassIconButton(
        glyph: AppGlyph.search,
        semanticLabel: _label,
        onPressed: () {},
      ),
    );

    final size = tester.getSize(find.byType(GlassIconButton));
    expect(size, const Size.square(AppSizes.dock));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(
      tester.widget<GlassSurface>(find.byType(GlassSurface)).borderRadius,
      BorderRadius.circular(AppRadius.capsule),
    );
    final glyph = findGlyph(AppGlyph.search);
    expect(tester.getSize(glyph), const Size.square(AppSizes.dockIcon));
    expect(
      tester.widget<GlyphIcon>(glyph).color,
      appTheme(tester, find.byType(GlassIconButton)).colorScheme.onSurface,
    );
  });

  testWidgets('AC-32: one labelled button node, one call per tap, silent', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var presses = 0;
    await pumpComponent(
      tester,
      GlassIconButton(
        glyph: AppGlyph.close,
        semanticLabel: _label,
        onPressed: () => presses++,
      ),
    );
    final calls = recordPlatformCalls(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel(_label)),
      isSemantics(isButton: true, hasTapAction: true, label: _label),
    );
    await tester.tap(find.byType(GlassIconButton));
    await tester.pumpAndSettle();

    expect(presses, 1);
    expect(calls, isEmpty);
    semantics.dispose();
  });
}
