import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

import '../app_harness.dart';
import '../large_text_phone.dart';
import 'about_screen_harness.dart';

const _shortSurface = Size(360, 200);

final _scrollable = find.descendant(
  of: find.byType(AboutScreen),
  matching: find.byType(Scrollable),
);
final _body = find.descendant(
  of: find.byType(AboutScreen),
  matching: find.text(AboutScreen.body),
);

Future<void> _openAbout(WidgetTester tester) async {
  await AppHarness(const []).pump(tester);
  await openAboutFromSettings(tester);
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.fling(_scrollable, const Offset(0, -2000), 2000);
  await tester.pumpAndSettle();
}

void _expectBodyEndVisible(WidgetTester tester) {
  final position = tester.state<ScrollableState>(_scrollable).position;
  final viewport = tester.getRect(_scrollable);
  expect(position.pixels, position.maxScrollExtent);
  expect(tester.getRect(_body).bottom, lessThanOrEqualTo(viewport.bottom));
}

void main() {
  testWidgets('AC-10: at text scale 2.0 About scrolls to its end', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    await _openAbout(tester);

    await _scrollToEnd(tester);

    expect(tester.takeException(), isNull);
    _expectBodyEndVisible(tester);
  });

  testWidgets('E-2: on a 200 dp tall view the body is fully reachable', (
    tester,
  ) async {
    tester.view.physicalSize = _shortSurface;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await _openAbout(tester);

    await _scrollToEnd(tester);

    expect(tester.takeException(), isNull);
    _expectBodyEndVisible(tester);
  });
}
