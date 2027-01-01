import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';

import '../app_harness.dart';
import '../screens/walkthrough_harness.dart';
import '../settings/general_harness.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

AppHarness _stored({required bool isSpoilerFree}) =>
    AppHarness(const [], preferenceStore: spoilerFreeStore(isSpoilerFree));

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      '#547 AC-37: step 1 at text scale $scaleName',
      goldenFile: 'goldens/walkthrough_warning_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpWalkthrough(tester);
      },
    );

    testGolden(
      '#547 AC-37: step 2 at text scale $scaleName',
      goldenFile: 'goldens/walkthrough_sync_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpWalkthrough(tester, step: WalkthroughStep.sync);
      },
    );
  }

  testGolden(
    '#547 AC-37: step 1 after trying a warning',
    goldenFile: 'goldens/walkthrough_warning_tried.png',
    pumpState: (tester) async {
      await pumpWalkthrough(tester);
      await tapAndSettle(tester, tryButton);
    },
  );

  testGolden(
    '#547 AC-37: step 1 on a phone that can\'t vibrate',
    goldenFile: 'goldens/walkthrough_warning_unavailable.png',
    pumpState: (tester) => pumpWalkthrough(
      tester,
      app: AppHarness(const [])..hapticDevice.isUnavailable = true,
    ),
  );

  testGolden(
    '#547 AC-37: step 1 on a 320×568 phone',
    goldenFile: 'goldens/walkthrough_warning_small_phone.png',
    surface: const Size(320, 568),
    pumpState: pumpWalkthrough,
  );

  for (final isOn in [true, false]) {
    final name = isOn ? 'on' : 'off';
    testGolden(
      '#547 AC-37: step 3 with Spoiler-free $name',
      goldenFile: 'goldens/walkthrough_spoiler_free_$name.png',
      pumpState: (tester) => pumpWalkthrough(
        tester,
        app: _stored(isSpoilerFree: isOn),
        step: WalkthroughStep.spoilerFree,
      ),
    );
  }

  testGolden(
    '#547 AC-37: step 3 after a failed save',
    goldenFile: 'goldens/walkthrough_spoiler_free_save_error.png',
    pumpState: (tester) async {
      final app = await pumpWalkthrough(
        tester,
        app: _stored(isSpoilerFree: true),
        step: WalkthroughStep.spoilerFree,
      );
      app.preferenceStore.failWrites = true;
      await tapSpoilerFree(tester);
    },
  );

  testGolden(
    '#547 AC-37: the Settings menu with How it works above About',
    goldenFile: 'goldens/settings_menu_how_it_works.png',
    pumpState: pumpGeneralMenu,
  );
}
