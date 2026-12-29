import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_system_insets.dart';
import 'scroll_end_screens_harness.dart';

void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  for (final screen in scrollEndScreens) {
    for (final homeIndicator in [0.0, 34.0]) {
      testWidgets('AC-1: ${screen.name} ends its scroll view with the scroll '
          'end clearance at a $homeIndicator px home indicator', (
        tester,
      ) async {
        _usePhone(tester);
        fakeSystemInsets(tester, homeIndicator: homeIndicator);

        await screen.open(tester);

        expectScrollEndClearance(screen.endPadding(tester));
      });
    }

    testWidgets('E-3: ${screen.name} keeps the scroll end clearance with the '
        'keyboard up over the home indicator', (tester) async {
      _usePhone(tester);
      fakeSystemInsets(tester, homeIndicator: 34, keyboard: 20);

      await screen.open(tester);

      expectScrollEndClearance(screen.endPadding(tester));
    });
  }
}
