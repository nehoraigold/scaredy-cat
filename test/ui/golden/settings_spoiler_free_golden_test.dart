import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../app_harness.dart';
import 'golden_test_case.dart';

void main() {
  for (final (name, isSpoilerFree) in [('on', true), ('off', false)]) {
    testGolden(
      '#108 AC-46: Settings with the spoiler-free switch $name',
      goldenFile: 'goldens/settings_screen_spoiler_free_$name.png',
      subject: find.byType(SettingsScreen),
      pumpState: (tester) async {
        final app = AppHarness(const []);
        await app.preferenceStore.writeBool(
          ScareVisibilitySettings.spoilerFreeKey,
          value: isSpoilerFree,
        );
        await app.pump(tester);
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
      },
    );
  }
}
