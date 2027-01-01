import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/components/playback/skip_hint_dots.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/scare_at.dart';
import '../find_glyph.dart';
import '../pressed_fill_probe.dart';
import 'component_harness.dart';

final _button = find.byType(SkipButton);

/// `textMuted` at 45%, as in the mockup.
final _disabled = AppLook.standard.colorScheme.onSurfaceVariant.withValues(
  alpha: 0.45,
);

const _phones = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

Future<List<int>> _pump(
  WidgetTester tester,
  int offset, {
  bool isEnabled = true,
}) async {
  final taps = <int>[];
  await pumpComponent(
    tester,
    SkipButton(
      offset: seconds(offset),
      onPressed: isEnabled ? () => taps.add(offset) : null,
      onHold: () => null,
    ),
  );
  return taps;
}

void main() {
  for (final (offset, number, label, glyph) in [
    (-5, '5', 'Back 5 seconds', AppGlyph.skipBack),
    (5, '5', 'Forward 5 seconds', AppGlyph.skipForward),
    (-15, '15', 'Back 15 seconds', AppGlyph.skipBack),
    (15, '15', 'Forward 15 seconds', AppGlyph.skipForward),
    (-30, '30', 'Back 30 seconds', AppGlyph.skipBack),
    (30, '30', 'Forward 30 seconds', AppGlyph.skipForward),
  ]) {
    testWidgets('#505 AC-17, AC-18: $offset s draws $number in its arrow and '
        'is heard as one button, "$label"', (tester) async {
      final semantics = tester.ensureSemantics();
      final taps = await _pump(tester, offset);

      expect(find.text(number), findsOneWidget);
      expect(findGlyph(glyph), findsOneWidget);
      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(find.bySemanticsLabel(number), findsNothing);

      await tester.tap(_button);
      expect(taps, [offset]);
      semantics.dispose();
    });
  }

  testWidgets('#505 AC-6: a disabled arrow is muted at 45%, heard as disabled '
      'and ignores a press', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, -5, isEnabled: false);

    final color = tester.widget<GlyphIcon>(findGlyph(AppGlyph.skipBack)).color;
    expect(color, isSameColorAs(_disabled, threshold: 0.003));
    expect(tester.widget<Text>(find.text('5')).style!.color, color);
    expect(
      tester.getSemantics(_button),
      isSemantics(
        label: 'Back 5 seconds',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    final press = await tester.press(_button);
    await tester.pumpAndSettle();
    expect(paintedFillColor(tester, pressedFillIn(_button)).a, 0);
    await press.up();
    semantics.dispose();
  });

  for (final isEnabled in [true, false]) {
    testWidgets('#403 AC-36: three dots sit under the arrow, inside the '
        'target, and look the same with enabled $isEnabled', (tester) async {
      await _pump(tester, 5, isEnabled: isEnabled);
      final button = tester.getRect(_button);
      final dots = find.descendant(
        of: find.byType(SkipHintDots),
        matching: find.byType(DecoratedBox),
      );

      expect(dots, findsNWidgets(3));
      for (final dot in tester.widgetList<DecoratedBox>(dots)) {
        final decoration = dot.decoration as BoxDecoration;
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.color, AppLook.standard.colorScheme.onSurfaceVariant);
      }
      final row = tester.getRect(find.byType(SkipHintDots));
      expect(row.size, const Size(3 * 5 + 2 * 4, 5));
      expect(row.center.dx, button.center.dx);
      expect(button.bottom - row.bottom, 4);
      expect(button.size, const Size.square(88));
      final arrow = tester.getRect(findGlyph(AppGlyph.skipForward));
      expect(arrow.center, button.center);
    });
  }

  testWidgets('#505 AC-19: taps and a long press are silent, with no splash '
      'or tooltip', (tester) async {
    final calls = PlatformCallRecorder.start(tester);
    final taps = await _pump(tester, 5);

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(taps, hasLength(1));
    await tester.longPress(_button);
    await tester.pumpAndSettle();

    expect(calls.sounds, 0);
    expect(calls.plainVibrations, 0);
    expect(calls.haptics, isEmpty);
    expect(find.byType(Tooltip), findsNothing);
    final ink = silentInkIn(tester, _button);
    expect(ink.splashFactory, NoSplash.splashFactory);
    expect(ink.enableFeedback, isFalse);
  }, variant: _phones);

  testWidgets('#505 AC-19: the pressed fill is a circle over the target', (
    tester,
  ) async {
    await _pump(tester, 5);
    final fill = pressedFillIn(_button);

    expect(tester.getSize(fill), const Size.square(88));
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: fill, matching: find.byType(DecoratedBox)).first,
    );
    expect((box.decoration as BoxDecoration).shape, BoxShape.circle);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#505 AC-19: with $name the pressed fill is a cut', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await _pump(tester, 5);
      final fill = pressedFillIn(_button);

      final press = await tester.press(_button);
      await tester.pump(kPressTimeout);
      expect(
        paintedFillColor(tester, fill),
        AppLook.standard.colorScheme.surfaceContainerHighest,
      );
      await press.up();
      await tester.pump();
      expect(paintedFillColor(tester, fill).a, 0);
      await tester.pump(kDoubleTapTimeout + AppMotion.quick);
    });
  }
}
