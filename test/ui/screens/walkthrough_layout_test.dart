import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/guide_row.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/spoiler_free_step.dart';
import 'package:scaredy_cat/ui/settings/settings_save_error_card.dart';

import '../large_text_phone.dart';
import '../settings/general_harness.dart';
import 'walkthrough_harness.dart';

const _smallPhone = Size(320, 568);

final _primary = find.byType(PrimaryActionButton);

final _lastContent = {
  WalkthroughStep.warning: tryButton,
  WalkthroughStep.sync: find.byType(GuideRow).last,
  WalkthroughStep.spoilerFree: find.text(SpoilerFreeStep.hint),
};

Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(
    inWalkthrough(find.byType(SingleChildScrollView)),
    const Offset(0, -5000),
  );
  await tester.pumpAndSettle();
}

/// Scrolls [step] to its end and checks that its last content is clear of
/// the buttons, which stay at [buttonPlace].
Future<void> _expectEndClear(
  WidgetTester tester,
  WalkthroughStep step, {
  required Rect buttonPlace,
}) async {
  await _scrollToEnd(tester);
  expect(
    tester.getBottomLeft(_lastContent[step]!).dy,
    lessThanOrEqualTo(buttonPlace.top),
    reason: '$step',
  );
  expect(tester.getRect(_primary), buttonPlace, reason: '$step');
  expect(tester.takeException(), isNull, reason: '$step');
}

void main() {
  testWidgets('#547 AC-35: on a small phone at 2x text every step scrolls '
      'clear of its buttons, which stay put and work', (tester) async {
    useLargeTextOnPhone(tester, surface: _smallPhone);
    final app = await pumpWalkthrough(tester);
    final place = tester.getRect(_primary);

    for (final step in WalkthroughStep.values) {
      expectStep(step);
      await _expectEndClear(tester, step, buttonPlace: place);
      if (step.next != null) await tapAndSettle(tester, nextButton);
    }

    app.preferenceStore.failWrites = true;
    await tester.ensureVisible(spoilerFreeSwitch);
    await tester.pumpAndSettle();
    await tester.tap(spoilerFreeSwitch);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSaveErrorCard), findsOneWidget);
    expect(find.text(SettingsSaveErrorCard.message.text), findsOneWidget);
    await _expectEndClear(
      tester,
      WalkthroughStep.spoilerFree,
      buttonPlace: place,
    );

    await tapAndSettle(tester, doneButton);
    expectBackOnSettings();
  });

  testWidgets('#547 AC-35: on a small phone at 2x text Skip works', (
    tester,
  ) async {
    useLargeTextOnPhone(tester, surface: _smallPhone);
    await pumpWalkthrough(tester);
    await _scrollToEnd(tester);

    await tapAndSettle(tester, skipButton);

    expectBackOnSettings();
  });

  testWidgets('#547 AC-36: Try doesn\'t scroll the page, and a new step starts '
      'at the top', (tester) async {
    useLargeTextOnPhone(tester, surface: _smallPhone);
    await pumpWalkthrough(tester);
    await tester.ensureVisible(tryButton);
    await tester.pumpAndSettle();
    final scrolled = scrollPositionOf(tester).pixels;
    expect(scrolled, greaterThan(0));

    await tapAndSettle(tester, tryButton);
    expect(scrollPositionOf(tester).pixels, scrolled);

    await tapAndSettle(tester, nextButton);
    expectStep(WalkthroughStep.sync);
    expect(scrollPositionOf(tester).pixels, 0);
  });
}
