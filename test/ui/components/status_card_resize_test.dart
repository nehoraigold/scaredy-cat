import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/haptic_check_status.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/haptic_status_message.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';

final _card = find.byType(AppCard);

Future<void> _pump(WidgetTester tester, HapticCheckStatus status) =>
    pumpComponent(
      tester,
      HapticStatusCard(status: status, onFelt: () {}, onNotFelt: () {}),
    );

double _height(WidgetTester tester) => tester.getSize(_card).height;

/// The settled card height in [status].
Future<double> _settledHeight(
  WidgetTester tester,
  HapticCheckStatus status,
) async {
  await _pump(tester, status);
  await tester.pumpAndSettle();
  return _height(tester);
}

/// Swaps [from] for [to] and returns the height halfway through the move.
Future<double> _midHeight(
  WidgetTester tester,
  HapticCheckStatus from,
  HapticCheckStatus to,
) async {
  await _settledHeight(tester, from);
  await _pump(tester, to);
  await tester.pump();
  await tester.pump(AppMotion.move ~/ 2);
  return _height(tester);
}

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  const notTested = HapticCheckStatus.notTested;
  const sent = HapticCheckStatus.sent;
  const felt = HapticCheckStatus.felt;

  testWidgets('the card grows to fit the answers, over move', (tester) async {
    final start = await _settledHeight(tester, notTested);
    final end = await _settledHeight(tester, sent);
    expect(end, greaterThan(start));

    final mid = await _midHeight(tester, notTested, sent);

    expect(mid, greaterThan(start));
    expect(mid, lessThan(end));
  });

  testWidgets('the card shrinks when the answers leave, over move', (
    tester,
  ) async {
    final start = await _settledHeight(tester, sent);
    final end = await _settledHeight(tester, felt);

    final mid = await _midHeight(tester, sent, felt);

    expect(mid, lessThan(start));
    expect(mid, greaterThan(end));
  });

  testWidgets('after "I felt it" the unchanged message stays still', (
    tester,
  ) async {
    final message = find.text(HapticStatusMessage.sent.text);
    await _settledHeight(tester, sent);
    final before = tester.getTopLeft(message);

    await _pump(tester, felt);
    await tester.pump();
    await tester.pump(AppMotion.fade ~/ 2);

    expect(message, findsOneWidget);
    expect(tester.getTopLeft(message), before);
    expect(
      find.ancestor(of: message, matching: find.byType(FadeTransition)),
      findsWidgets,
    );
    for (final fade in tester.widgetList<FadeTransition>(
      find.ancestor(of: message, matching: find.byType(FadeTransition)),
    )) {
      expect(fade.opacity.value, 1);
    }
  });

  testWidgets('changed words cross-fade top-aligned, so no glyph shifts', (
    tester,
  ) async {
    await _settledHeight(tester, notTested);
    final top = tester.getTopLeft(find.byType(GlyphIcon)).dy;

    await _pump(tester, sent);
    await tester.pump();
    await tester.pump(AppMotion.fade ~/ 2);

    expect(find.byType(GlyphIcon), findsNWidgets(2));
    for (final glyph in find.byType(GlyphIcon).evaluate()) {
      expect(tester.getTopLeft(find.byWidget(glyph.widget)).dy, top);
    }
  });

  testWidgets('#243 AC-8: the card resizes over move, top-aligned, clipped', (
    tester,
  ) async {
    await _pump(tester, notTested);

    final size = tester.widget<AnimatedSize>(
      find.descendant(of: _card, matching: find.byType(AnimatedSize)),
    );
    expect(size.duration, AppMotion.move);
    expect(size.alignment, Alignment.topCenter);
    expect(size.clipBehavior, Clip.hardEdge);
  });

  testWidgets('with reduce motion the height cuts in one frame', (
    tester,
  ) async {
    _reduceMotion(tester);
    final end = await _settledHeight(tester, felt);
    await _settledHeight(tester, sent);

    await _pump(tester, felt);

    expect(_height(tester), end);
    expect(find.byType(AnimatedSize), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
