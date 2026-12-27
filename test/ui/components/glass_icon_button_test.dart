import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../record_platform_messages.dart';
import 'component_harness.dart';

const _label = 'Search movies';

void main() {
  testWidgets('AC-32: a round dock-sized glass button, 48 dp or more', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      GlassIconButton(
        icon: Icons.search_rounded,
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
    final icon = tester.widget<Icon>(find.byIcon(Icons.search_rounded));
    expect(icon.size, AppSizes.dockIcon);
    expect(
      icon.color,
      appTheme(tester, find.byType(GlassIconButton)).colorScheme.secondary,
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
        icon: Icons.close_rounded,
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
