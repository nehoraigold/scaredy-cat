import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/haptic_check_status.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/haptic_status_message.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

final _felt = find.text(HapticStatusCard.feltLabel);
final _notFelt = find.text(HapticStatusCard.notFeltLabel);

Future<void> _pumpCard(
  WidgetTester tester,
  HapticCheckStatus status, {
  VoidCallback? onFelt,
  VoidCallback? onNotFelt,
}) => pumpComponent(
  tester,
  HapticStatusCard(
    status: status,
    onFelt: onFelt ?? () {},
    onNotFelt: onNotFelt ?? () {},
  ),
);

Finder get _liveRegion => find.descendant(
  of: find.byType(HapticStatusCard),
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && (widget.properties.liveRegion ?? false),
  ),
);

// The words and the action fade in their own switchers.
Iterable<Duration> _fadeDurations(WidgetTester tester) => tester
    .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
    .map((switcher) => switcher.duration);

void main() {
  for (final status in HapticCheckStatus.values) {
    testWidgets('E-7: ${status.name} is a live region with icon and words', (
      tester,
    ) async {
      await _pumpCard(tester, status);
      final message = HapticStatusMessage.of(status);

      expect(_liveRegion, findsOneWidget);
      expect(find.text(message.text), findsOneWidget);
      expect(findGlyph(message.glyph), findsOneWidget);
    });

    testWidgets('E-9: the felt question shows only in sent (${status.name})', (
      tester,
    ) async {
      await _pumpCard(tester, status);
      final expected = status == HapticCheckStatus.sent
          ? findsOneWidget
          : findsNothing;

      expect(_felt, expected);
      expect(_notFelt, expected);
    });
  }

  testWidgets('the felt answers call their callbacks', (tester) async {
    final answers = <String>[];
    await _pumpCard(
      tester,
      HapticCheckStatus.sent,
      onFelt: () => answers.add('felt'),
      onNotFelt: () => answers.add('notFelt'),
    );

    await tester.tap(_felt);
    await tester.tap(_notFelt);

    expect(answers, ['felt', 'notFelt']);
  });

  testWidgets('a warning uses the error color for icon and words', (
    tester,
  ) async {
    await _pumpCard(tester, HapticCheckStatus.notFelt);
    const message = HapticStatusMessage.notFelt;
    final scheme = appTheme(tester, find.byType(HapticStatusCard)).colorScheme;

    expect(
      tester.widget<GlyphIcon>(findGlyph(message.glyph)).color,
      scheme.error,
    );
    expect(
      tester.widget<Text>(find.text(message.text)).style?.color,
      scheme.error,
    );
  });

  testWidgets('the swap fades for 150 ms', (tester) async {
    await _pumpCard(tester, HapticCheckStatus.notTested);

    expect(
      _fadeDurations(tester),
      everyElement(const Duration(milliseconds: 150)),
    );
  });

  testWidgets('E-8: with reduce-motion the swap is instant', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await _pumpCard(tester, HapticCheckStatus.notTested);

    expect(_fadeDurations(tester), everyElement(Duration.zero));
  });
}
