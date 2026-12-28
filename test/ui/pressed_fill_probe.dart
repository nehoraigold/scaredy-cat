import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/silent_tap_target.dart';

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
