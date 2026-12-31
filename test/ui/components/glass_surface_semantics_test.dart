import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

import 'component_harness.dart';

const _label = 'Open the movie';

Future<void> _pumpWrapped(WidgetTester tester, {VoidCallback? onTap}) =>
    pumpComponent(
      tester,
      Semantics(
        container: true,
        button: onTap != null,
        label: _label,
        onTap: onTap,
        child: GlassSurface(
          borderRadius: BorderRadius.circular(AppRadius.raisedCard),
          onTap: onTap,
          child: const SizedBox(width: 200, height: 56),
        ),
      ),
    );

SemanticsNode _wrapper(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(_label));

void main() {
  testWidgets('#282 AC-8: a tappable surface leaves its caller the only, '
      'labeled tap node', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await _pumpWrapped(tester, onTap: () => taps++);

    expect(_wrapper(tester).childrenCount, 0);
    expect(
      find.semantics.byAction(SemanticsAction.tap).evaluate().map((n) => n.id),
      [_wrapper(tester).id],
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    tester.semantics.tap(find.semantics.byLabel(_label));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('#282 AC-8: a surface without onTap adds no semantics node', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpWrapped(tester);

    expect(_wrapper(tester).childrenCount, 0);
    expect(find.semantics.byAction(SemanticsAction.tap), findsNothing);
    semantics.dispose();
  });
}
