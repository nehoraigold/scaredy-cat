import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/warning_test_row.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../fakes/movie_payloads.dart';
import 'startup_harness.dart';

const _targets = {
  'iOS': (platform: TargetPlatform.iOS, isWeb: false, hasRow: true),
  'Android': (platform: TargetPlatform.android, isWeb: false, hasRow: true),
  'web': (platform: TargetPlatform.android, isWeb: true, hasRow: false),
  'macOS': (platform: TargetPlatform.macOS, isWeb: false, hasRow: false),
};

void main() {
  for (final MapEntry(key: name, value: target) in _targets.entries) {
    testWidgets('AC-7: on $name, Warnings ${target.hasRow ? 'shows' : 'hides'} '
        'the test row', (tester) async {
      await StartupHarness(
        platform: target.platform,
        isWeb: target.isWeb,
        bundledMovies: MoviePayloads.twoMovies,
      ).start(tester);
      await tester.tap(find.text(SettingsScreen.heading).first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(SettingsAreaRow, WarningsArea.title),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(WarningTestRow.title),
        target.hasRow ? findsOneWidget : findsNothing,
      );
    });
  }
}
