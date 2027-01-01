import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_fade.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../navigation/now_playing_harness.dart';
import '../navigation/search_motion_harness.dart';
import '../navigation/tab_slide_harness.dart';
import 'component_harness.dart';

final _blur = find.byType(BackdropFilter);

final _glass = GlassSurface(
  borderRadius: BorderRadius.circular(20),
  child: const SizedBox(width: 200, height: 56, child: TextField()),
);

BackdropFilter _filterOf(WidgetTester tester) => tester.widget(_blur);

double _fillOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(of: _blur, matching: find.byType(Opacity)).first,
    )
    .opacity;

Color _shadowOf(WidgetTester tester) {
  final box = find.descendant(
    of: find.byType(GlassSurface),
    matching: find.byType(DecoratedBox),
  );
  final decoration = tester.widget<DecoratedBox>(box.first).decoration;
  return (decoration as BoxDecoration).boxShadow!.single.color;
}

/// The widgets between [element] and the bottom bar that fade what is below
/// them, which would drop its blur.
List<Widget> _fadesOver(Element element) {
  final fades = <Widget>[];
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is FadeTransition || (widget is Opacity && widget.opacity < 1)) {
      fades.add(widget);
    }
    return widget is! MovieSearchDock;
  });
  return fades;
}

void main() {
  final shadow = AppLook.standard.elevation.glass.shadow.single.color;

  testWidgets('#546 E-3: half faded glass keeps its blur and fades each of '
      'its layers', (tester) async {
    await pumpComponent(tester, GlassFade(opacity: 0.5, child: _glass));

    expect(_filterOf(tester).filter, isNot(GlassSurface.backdrop));
    expect(_fillOpacity(tester), 0.5);
    expect(_shadowOf(tester).a, closeTo(shadow.a / 2, 1e-6));
  });

  testWidgets('#546 E-3: glass faded in fully is the glass with no fade', (
    tester,
  ) async {
    for (final glass in [_glass, GlassFade(opacity: 1, child: _glass)]) {
      await pumpComponent(tester, glass);

      expect(_filterOf(tester).filter, GlassSurface.backdrop);
      expect(_fillOpacity(tester), 1);
      expect(_shadowOf(tester), shadow);
    }
  });

  testWidgets('#546: a fade never rebuilds what is on the glass', (
    tester,
  ) async {
    EditableTextState input() => tester.state(find.byType(EditableText));
    await pumpComponent(tester, GlassFade(opacity: 0, child: _glass));
    final before = input();

    for (final opacity in [0.5, 1.0, 0.5]) {
      await pumpComponent(tester, GlassFade(opacity: opacity, child: _glass));
      expect(input(), same(before));
    }
  });

  testWidgets('#546 E-3: mid-transition, nothing in the bottom bar fades over '
      'a blur', (tester) async {
    usePhone(tester);
    await playThenLeave(tester);
    final blurs = find.descendant(
      of: find.byType(MovieSearchDock),
      matching: _blur,
    );

    for (final change in ['opening', 'closing']) {
      await tapSearchButton(tester);
      await tester.pump(ms(50));
      expect(searchProgress(tester), inExclusiveRange(0, 1));

      expect(blurs, findsNWidgets(4), reason: change);
      for (final blur in blurs.evaluate()) {
        expect(_fadesOver(blur), isEmpty, reason: change);
      }
      await tester.pumpAndSettle();
    }
  });
}
