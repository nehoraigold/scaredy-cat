import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The one [PressedFill] inside [scope], or the first one when [first].
Finder pressedFillIn(Finder scope, {bool first = false}) {
  final fills = find.descendant(of: scope, matching: find.byType(PressedFill));
  return first ? fills.first : fills;
}

/// The color [fill] paints on this frame, part way through any fade.
Color paintedFillColor(WidgetTester tester, Finder fill) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: fill, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as BoxDecoration).color!;
}

/// The Material ink inside the [SilentTapTarget] in [scope].
InkWell silentInkIn(WidgetTester tester, Finder scope) =>
    tester.widget<InkWell>(
      find
          .descendant(
            of: find.descendant(
              of: scope,
              matching: find.byType(SilentTapTarget),
            ),
            matching: find.byType(InkWell),
          )
          .first,
    );

/// Holds a press on [target] and checks that [fill] fades in to [full] over
/// [AppMotion.quick], then fades out over it again on release.
///
/// A target inside another tap target is [nested]: the press shows only once
/// [kPressTimeout] has passed with no winner between the two.
Future<void> expectPressFades(
  WidgetTester tester, {
  required Finder target,
  required Finder fill,
  required Color full,
  bool nested = false,
}) async {
  final press = await tester.startGesture(tester.getCenter(target));
  await tester.pump(nested ? kPressTimeout : Duration.zero);
  await _expectFade(tester, fill, from: 0, to: full.a);
  expect(paintedFillColor(tester, fill), full);

  await press.up();
  await tester.pump();
  await _expectFade(tester, fill, from: full.a, to: 0);
}

Future<void> _expectFade(
  WidgetTester tester,
  Finder fill, {
  required double from,
  required double to,
}) async {
  await tester.pump(AppMotion.quick ~/ 2);
  final midway = paintedFillColor(tester, fill).a;
  expect(midway, inExclusiveRange(min(from, to), max(from, to)));
  await tester.pump(AppMotion.quick ~/ 2);
  expect(paintedFillColor(tester, fill).a, closeTo(to, 1e-9));
}
