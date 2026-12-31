import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';

final _switch = find.byType(SettingsSwitch);
final _track = find.descendant(
  of: _switch,
  matching: find.byType(AnimatedContainer),
);
final _thumb = find.descendant(of: _track, matching: find.byType(Container));

/// Pumps a switch at [value], left to right unless [textDirection] says not.
Future<void> _pump(
  WidgetTester tester, {
  required bool value,
  TextDirection textDirection = TextDirection.ltr,
}) => pumpComponent(
  tester,
  Directionality(
    textDirection: textDirection,
    child: SettingsSwitch(value: value),
  ),
);

BoxDecoration _fill(WidgetTester tester) =>
    tester.widget<Container>(_containerOf(tester)).decoration! as BoxDecoration;

BoxDecoration _edge(WidgetTester tester) =>
    tester.widget<Container>(_containerOf(tester)).foregroundDecoration!
        as BoxDecoration;

// The track's own Container, which AnimatedContainer builds.
Finder _containerOf(WidgetTester tester) =>
    find.descendant(of: _track, matching: find.byType(Container)).first;

ColorScheme _colors(WidgetTester tester) =>
    appTheme(tester, _switch).colorScheme;

/// The thumb's offset from the track's start edge, along x.
double _thumbOffset(WidgetTester tester) =>
    tester.getTopLeft(_thumb.last).dx - tester.getTopLeft(_track).dx;

void main() {
  for (final value in [true, false]) {
    testWidgets('AC-6: the track is 60x32 and the thumb 36x26 when '
        '${value ? 'on' : 'off'}, with no Material Switch', (tester) async {
      await _pump(tester, value: value);

      expect(tester.getSize(_track), const Size(60, 32));
      expect(tester.getSize(_thumb.last), const Size(36, 26));
      expect(find.byType(Switch), findsNothing);
    });
  }

  testWidgets('AC-6: on is a primary fill and edge, thumb at the end', (
    tester,
  ) async {
    await _pump(tester, value: true);
    final colors = _colors(tester);

    expect(_fill(tester).color, colors.primary);
    expect(_edge(tester).border, Border.all(color: colors.primary));
    expect(_thumbOffset(tester), 60 - 3 - 36);
    expect(tester.getTopLeft(_thumb.last).dy - tester.getTopLeft(_track).dy, 3);
  });

  testWidgets('AC-6: off is an outline fill and a muted edge, thumb at the '
      'start', (tester) async {
    await _pump(tester, value: false);
    final colors = _colors(tester);

    expect(_fill(tester).color, colors.outline);
    expect(_edge(tester).border, Border.all(color: colors.onSurfaceVariant));
    expect(_thumbOffset(tester), 3);
  });

  testWidgets('AC-7: in right-to-left text, on puts the thumb at the left', (
    tester,
  ) async {
    await _pump(tester, value: true, textDirection: TextDirection.rtl);

    expect(_thumbOffset(tester), 3);
  });

  testWidgets('AC-7: in right-to-left text, off puts the thumb at the right', (
    tester,
  ) async {
    await _pump(tester, value: false, textDirection: TextDirection.rtl);

    expect(_thumbOffset(tester), 21);
  });

  testWidgets('AC-8: the thumb slides over the quick duration', (tester) async {
    await _pump(tester, value: false);

    await _pump(tester, value: true);
    await tester.pump(AppMotion.quick ~/ 2);
    final halfway = _thumbOffset(tester);
    await tester.pump(AppMotion.quick ~/ 2);

    expect(halfway, inExclusiveRange(3, 21));
    expect(_thumbOffset(tester), 21);
  });

  testWidgets('AC-8: with reduce motion the thumb jumps at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, value: false);

    await _pump(tester, value: true);
    await tester.pump();

    expect(_thumbOffset(tester), 21);
  });

  testWidgets('E-6: a flip back mid-slide settles at the new value', (
    tester,
  ) async {
    await _pump(tester, value: false);
    await _pump(tester, value: true);
    await tester.pump(AppMotion.quick ~/ 2);

    await _pump(tester, value: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_thumbOffset(tester), 3);
  });

  testWidgets('E-8: the switch alone takes no taps', (tester) async {
    await _pump(tester, value: false);

    final semantics = tester.ensureSemantics();

    for (final type in [GestureDetector, InkWell, Listener]) {
      expect(
        find.descendant(of: _switch, matching: find.byType(type)),
        findsNothing,
      );
    }
    expect(
      tester.getSemantics(_switch),
      isNot(isSemantics(hasTapAction: true)),
    );
    semantics.dispose();
  });

  testWidgets('AC-17: the switch reports its toggled state', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, value: true);

    expect(
      tester.getSemantics(_switch),
      isSemantics(hasToggledState: true, isToggled: true),
    );
    semantics.dispose();
  });
}
