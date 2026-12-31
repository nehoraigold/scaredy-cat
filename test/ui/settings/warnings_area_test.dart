import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector_option.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/warn_me_selector_row.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../screens/settings_screen_harness.dart';
import 'warnings_harness.dart';

const _key = WarningLeadTimePreference.key;

void main() {
  testWidgets('AC-1: Warn me shows At scare, 3 s, 5 s and 10 s, with 3 s '
      'selected on a fresh install', (tester) async {
    await pumpWarnings(tester);

    for (final label in warnMeOptions) {
      expect(inWarnMeRow(find.text(label)), findsOneWidget);
    }
    expect(selectedWarnMe(tester), '3 s');
  });

  testWidgets('AC-36: the row is titled Warn me with its help text', (
    tester,
  ) async {
    await pumpWarnings(tester);

    expect(find.text(WarnMeSelectorRow.title), findsOneWidget);
    expect(find.text('Warn me'), findsOneWidget);
    expect(find.text('How long before each jump scare'), findsOneWidget);
  });

  testWidgets('AC-36: each option is read by a screen reader with its '
      'label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpWarnings(tester);

    for (final label in warnMeOptions) {
      final cell = find.ancestor(
        of: inWarnMeRow(find.text(label)),
        matching: find.byType(ChoiceSelectorOption),
      );
      expect(
        tester.getSemantics(cell),
        isSemantics(label: label, isChecked: label == '3 s'),
      );
    }
    semantics.dispose();
  });

  testWidgets('AC-3: a choice is stored and shown after a restart', (
    tester,
  ) async {
    final app = await pumpWarnings(tester);

    await chooseWarnMe(tester, '5 s');
    expect(await app.preferenceStore.readInt(_key), 5);
    await app.remount(tester);
    await tapBarTab(tester, 'Settings');
    expect(warningsSummary(tester), '5 s before');
    await openArea(tester, WarningsArea.title);

    expect(selectedWarnMe(tester), '5 s');
  });

  testWidgets('AC-6: a failed write reverts the choice and shows the error '
      'card', (tester) async {
    final app = await pumpWarnings(tester);
    app.preferenceStore.failWrites = true;

    await chooseWarnMe(tester, '10 s');

    expect(selectedWarnMe(tester), '3 s');
    expect(find.text(SettingsSaveErrorCard.message.text), findsOneWidget);
    expect(app.preferenceStore.containsKey(_key), isFalse);
  });

  testWidgets('AC-34: the menu summary names the lead and follows a choice', (
    tester,
  ) async {
    final app = await pumpWarningsMenu(tester);
    expect(warningsSummary(tester), '3 s before');

    for (final (option, summary) in [
      ('At scare', 'At scare'),
      ('5 s', '5 s before'),
      ('10 s', '10 s before'),
      ('3 s', '3 s before'),
    ]) {
      await openArea(tester, WarningsArea.title);
      await chooseWarnMe(tester, option);
      await app.systemBack(tester);

      expect(warningsSummary(tester), summary);
    }
  });

  testWidgets('AC-35: Warnings is the first area, before Display & Motion', (
    tester,
  ) async {
    await pumpWarningsMenu(tester);

    final warnings = tester.getTopLeft(
      find.widgetWithText(SettingsAreaRow, WarningsArea.title),
    );
    final displayMotion = tester.getTopLeft(
      find.widgetWithText(SettingsAreaRow, DisplayMotionArea.title),
    );
    expect(warnings.dy, lessThan(displayMotion.dy));
  });

  testWidgets('AC-43: rapid taps leave the last choice stored and shown', (
    tester,
  ) async {
    final app = await pumpWarnings(tester);

    for (final label in ['10 s', 'At scare', '5 s']) {
      await tester.tap(inWarnMeRow(find.text(label)));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(selectedWarnMe(tester), '5 s');
    expect(await app.preferenceStore.readInt(_key), 5);
  });
}
