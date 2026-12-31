import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';

const _plain = StatusMessage(AppGlyph.bell, 'Not checked yet.');
const _asking = StatusMessage(AppGlyph.checkCircle, 'Sent. Did it arrive?');

/// A card's states: a message alone, a new message with an action, and the
/// same message once the action has left.
enum _CardState { plain, asking, answered }

final _card = find.byType(AppCard);

Future<void> _pump(WidgetTester tester, _CardState status) => pumpComponent(
  tester,
  StatusCard(
    message: status == _CardState.plain ? _plain : _asking,
    stateKey: status,
    action: status == _CardState.asking ? _action : null,
  ),
);

const _action = SecondaryActionButton(
  label: 'Yes',
  onPressed: null,
  size: SecondaryActionSize.inCard,
);

double _height(WidgetTester tester) => tester.getSize(_card).height;

/// The settled card height in [status].
Future<double> _settledHeight(WidgetTester tester, _CardState status) async {
  await _pump(tester, status);
  await tester.pumpAndSettle();
  return _height(tester);
}

/// Swaps [from] for [to] and returns the height halfway through the move.
Future<double> _midHeight(
  WidgetTester tester,
  _CardState from,
  _CardState to,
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
  const plain = _CardState.plain;
  const asking = _CardState.asking;
  const answered = _CardState.answered;

  testWidgets('the card grows to fit the answers, over move', (tester) async {
    final start = await _settledHeight(tester, plain);
    final end = await _settledHeight(tester, asking);
    expect(end, greaterThan(start));

    final mid = await _midHeight(tester, plain, asking);

    expect(mid, greaterThan(start));
    expect(mid, lessThan(end));
  });

  testWidgets('the card shrinks when the answers leave, over move', (
    tester,
  ) async {
    final start = await _settledHeight(tester, asking);
    final end = await _settledHeight(tester, answered);

    final mid = await _midHeight(tester, asking, answered);

    expect(mid, lessThan(start));
    expect(mid, greaterThan(end));
  });

  testWidgets('after an answer the unchanged message stays still', (
    tester,
  ) async {
    final message = find.text(_asking.text);
    await _settledHeight(tester, asking);
    final before = tester.getTopLeft(message);

    await _pump(tester, answered);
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
    await _settledHeight(tester, plain);
    final top = tester.getTopLeft(find.byType(GlyphIcon)).dy;

    await _pump(tester, asking);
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
    await _pump(tester, plain);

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
    final end = await _settledHeight(tester, answered);
    await _settledHeight(tester, asking);

    await _pump(tester, answered);

    expect(_height(tester), end);
    expect(find.byType(AnimatedSize), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
