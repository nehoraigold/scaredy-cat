import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/haptic_check_status.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/status_card.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';

import 'component_harness.dart';

const _normal = StatusMessage(AppGlyph.bell, 'Background warnings are on.');
const _warning = StatusMessage(AppGlyph.scareWarning, 'Off.', isWarning: true);

final _glyph = find.byType(GlyphIcon);

Future<void> _pump(WidgetTester tester, StatusMessage message) =>
    pumpComponent(tester, StatusCard(message: message, stateKey: message));

void main() {
  testWidgets('#254 AC-3: an AppCard with 16 padding, a 30 dp glyph at the '
      'top, 14 to the 16/1.4/w400 text', (tester) async {
    await _pump(tester, _normal);
    final card = tester.getTopLeft(find.byType(AppCard));
    final text = find.text(_normal.text);
    final style = tester.widget<Text>(text).style!;

    expect(find.byType(AppCard), findsOneWidget);
    expect(tester.getTopLeft(_glyph) - card, const Offset(16, 16));
    expect(tester.getSize(_glyph), const Size.square(30));
    expect(tester.getTopLeft(text).dx - tester.getTopRight(_glyph).dx, 14);
    expect(tester.getTopLeft(text).dy, tester.getTopLeft(_glyph).dy);
    expect(
      (style.fontSize, style.height, style.fontWeight),
      (16, 1.4, FontWeight.w400),
    );
  });

  testWidgets('#254 AC-3: the old surfaceContainer box is gone', (
    tester,
  ) async {
    await _pump(tester, _normal);
    final scheme = appTheme(tester, find.byType(StatusCard)).colorScheme;
    final boxes = tester.widgetList<DecoratedBox>(find.byType(DecoratedBox));

    for (final box in boxes) {
      final decoration = box.decoration;
      if (decoration is BoxDecoration) {
        expect(decoration.color, isNot(scheme.surfaceContainer));
      }
    }
  });

  testWidgets('#254 AC-4: a normal state draws the glyph in secondary and '
      'the text in onSurface', (tester) async {
    await _pump(tester, _normal);
    final scheme = appTheme(tester, find.byType(StatusCard)).colorScheme;

    expect(tester.widget<GlyphIcon>(_glyph).color, scheme.secondary);
    expect(
      tester.widget<Text>(find.text(_normal.text)).style?.color,
      scheme.onSurface,
    );
  });

  testWidgets('#254 AC-5: a warning draws glyph and text in error', (
    tester,
  ) async {
    await _pump(tester, _warning);
    final scheme = appTheme(tester, find.byType(StatusCard)).colorScheme;

    expect(tester.widget<GlyphIcon>(_glyph).color, scheme.error);
    expect(
      tester.widget<Text>(find.text(_warning.text)).style?.color,
      scheme.error,
    );
  });

  testWidgets('#254 AC-3: message to action is 14', (tester) async {
    const action = SizedBox(key: Key('action'), height: 10);
    await pumpComponent(
      tester,
      const StatusCard(message: _normal, stateKey: 1, action: action),
    );
    final row = find.ancestor(
      of: find.text(_normal.text),
      matching: find.byType(Row),
    );

    expect(
      tester.getTopLeft(find.byKey(const Key('action'))).dy -
          tester.getBottomLeft(row.first).dy,
      14,
    );
  });

  testWidgets('#254 E-2: the live region and the fade sit inside the card, '
      'so the card itself never fades', (tester) async {
    await _pump(tester, _normal);
    final insideCard = find.descendant(
      of: find.byType(AppCard),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && (widget.properties.liveRegion ?? false),
      ),
    );

    expect(insideCard, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppCard),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byType(AppCard),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsNothing,
    );
  });

  testWidgets('#254 E-2: a status change keeps the same card', (tester) async {
    Widget card(HapticCheckStatus status) =>
        HapticStatusCard(status: status, onFelt: () {}, onNotFelt: () {});
    await pumpComponent(tester, card(HapticCheckStatus.notTested));
    final before = tester.element(find.byType(AppCard));

    await pumpComponent(tester, card(HapticCheckStatus.sent));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AppCard), findsOneWidget);
    expect(tester.element(find.byType(AppCard)), same(before));
  });
}
