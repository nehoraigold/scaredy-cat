import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector_option.dart';
import 'package:scaredy_cat/ui/settings/warn_about_selector_row.dart';
import 'package:scaredy_cat/ui/settings/warn_me_selector_row.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../find_back_button.dart';
import '../screens/settings_screen_harness.dart';
import 'warnings_harness.dart';

const _key = ScareFilterPreference.key;
const _options = ['All scares', 'Major only'];

void main() {
  testWidgets('AC-5: Warn me about sits after Warn me, with All scares '
      'selected and its help text', (tester) async {
    await pumpWarnings(tester);

    expect(find.text(WarnAboutSelectorRow.title), findsOneWidget);
    expect(find.text('Major only skips the minor ones'), findsOneWidget);
    for (final label in _options) {
      expect(inWarnAboutRow(find.text(label)), findsOneWidget);
    }
    expect(selectedWarnAbout(tester), 'All scares');
    expect(
      tester.getTopLeft(find.byType(WarnAboutSelectorRow)).dy,
      greaterThan(tester.getTopLeft(find.byType(WarnMeSelectorRow)).dy),
    );
  });

  testWidgets('AC-5: each option is a radio announced with its state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpWarnings(tester);

    for (final label in _options) {
      final cell = find.ancestor(
        of: inWarnAboutRow(find.text(label)),
        matching: find.byType(ChoiceSelectorOption),
      );
      expect(
        tester.getSemantics(cell),
        isSemantics(label: label, isChecked: label == 'All scares'),
      );
    }
    semantics.dispose();
  });

  testWidgets('AC-5, AC-2: tapping Major only selects and saves it, and it '
      'survives a restart', (tester) async {
    final app = await pumpWarnings(tester);

    await tester.tap(inWarnAboutRow(find.text('Major only')));
    await tester.pumpAndSettle();
    expect(selectedWarnAbout(tester), 'Major only');
    expect(await app.preferenceStore.readBool(_key), isTrue);

    await app.remount(tester);
    await tapBarTab(tester, 'Settings');
    await openArea(tester, WarningsArea.title);
    expect(selectedWarnAbout(tester), 'Major only');
  });

  testWidgets('AC-18: the Warnings summary follows either choice', (
    tester,
  ) async {
    await pumpWarningsMenu(tester, majorOnly: true);
    expect(warningsSummary(tester), '3 s before · Major only');

    await openArea(tester, WarningsArea.title);
    await tester.tap(inWarnAboutRow(find.text('All scares')));
    await chooseWarnMe(tester, '5 s');
    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    expect(warningsSummary(tester), '5 s before');
  });
}
