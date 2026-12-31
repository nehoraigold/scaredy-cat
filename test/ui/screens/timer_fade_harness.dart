import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../fake_system_insets.dart';
import 'bottom_fade_harness.dart';
import 'movie_timer_harness.dart';

/// The space between the timer's header and its controls.
final dialArea = find.byType(MovieTimerDial);

/// The fade at the bottom of [dialArea], when there's more to scroll to.
final dialFade = fadeIn(dialArea);

/// The status and navigation bars of a small Android phone.
void fakeSystemBars(WidgetTester tester) =>
    fakeSystemInsets(tester, top: 24, homeIndicator: 48);

void _expectInside(Rect area, Rect part) =>
    expect(area.inflate(0.01).expandToInclude(part), area.inflate(0.01));

/// The ring and the description under it, if any, show in full: there's
/// nothing to scroll to and no fade.
void expectDialFits(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expect(topBlockPosition(tester).maxScrollExtent, 0);
  expect(dialFade, findsNothing);
  final area = tester.getRect(dialArea);
  final ring = tester.getRect(find.byType(TimerRing));
  _expectInside(area, ring);
  final details = find.byType(NextScareDetails);
  if (details.evaluate().isEmpty) return;
  _expectInside(area, tester.getRect(details));
  expect(tester.getRect(details).top, greaterThanOrEqualTo(ring.bottom));
}

/// There's more to scroll to, and exactly one fade, on the area's bottom
/// edge, shows it.
void expectDialFades(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expect(topBlockPosition(tester).extentAfter, greaterThan(0));
  expect(dialFade, findsOneWidget);
  final area = tester.getRect(dialArea);
  expect(
    fadeRectIn(tester, dialArea),
    Rect.fromLTRB(
      area.left,
      area.bottom - AppTimerLayout.detailsFade,
      area.right,
      area.bottom,
    ),
  );
}

/// Nothing looks cut off by accident: everything fits, or a fade shows
/// there's more.
void expectCutOffCleanly(WidgetTester tester) =>
    topBlockPosition(tester).maxScrollExtent == 0
    ? expectDialFits(tester)
    : expectDialFades(tester);

/// Scrolls the area to its end, or back to its start, and settles.
Future<void> scrollDial(WidgetTester tester, {required bool toEnd}) async {
  final position = topBlockPosition(tester);
  position.jumpTo(toEnd ? position.maxScrollExtent : 0);
  await tester.pumpAndSettle();
}
