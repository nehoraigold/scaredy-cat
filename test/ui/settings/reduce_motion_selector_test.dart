import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_selector_row.dart';

import '../../fakes/gated_preference_store.dart';
import '../screens/settings_screen_harness.dart';
import 'display_motion_harness.dart';

final _header = find.byType(ScreenHeader);
final _errorText = find.text(SettingsSaveErrorCard.message.text);
const _key = ReduceMotionPreference.key;

void main() {
  testWidgets('AC-1: the row shows Auto, On and Off side by side with its '
      'help text, and no switch', (tester) async {
    await pumpDisplayMotion(tester);

    expect(find.text(ReduceMotionSelectorRow.title), findsOneWidget);
    expect(find.text('Auto matches your system settings'), findsOneWidget);
    expect(find.text('Matches your phone until you change it'), findsNothing);
    expect(inReduceMotionRow(find.byType(SettingsSwitch)), findsNothing);
    final centers = [
      for (final label in [autoOption, onOption, offOption])
        tester.getCenter(reduceMotionOption(label)),
    ];
    expect(centers.map((center) => center.dy).toSet(), hasLength(1));
    expect(
      centers[0].dx < centers[1].dx && centers[1].dx < centers[2].dx,
      true,
    );
  });

  testWidgets('AC-7: each choice survives a restart, stored as true, false '
      'or no value', (tester) async {
    final app = await pumpDisplayMotion(tester);

    for (final (label, stored) in [
      (onOption, true),
      (offOption, false),
      (autoOption, null),
    ]) {
      await chooseReduceMotion(tester, label);
      expect(await app.preferenceStore.readBool(_key), stored);
      expect(app.preferenceStore.containsKey(_key), stored != null);
      await app.remount(tester);
      await tapBarTab(tester, 'Settings');
      await openArea(tester, DisplayMotionArea.title);

      expect(selectedOption(tester), label);
    }
  });

  testWidgets('AC-17: tapping the selected option saves nothing', (
    tester,
  ) async {
    final store = GatedPreferenceStore();
    await pumpBareRow(tester, store);
    store.pendingReads.single.complete(null);
    await tester.pump();

    await tester.tap(reduceMotionOption(autoOption));
    await tester.pumpAndSettle();

    expect(store.written, isEmpty);
    expect(selectedOption(tester), autoOption);
  });

  testWidgets('AC-18: a failed write reverts the selection and pill and '
      'shows the error card', (tester) async {
    final app = await pumpDisplayMotion(tester);
    app.preferenceStore.failWrites = true;

    await chooseReduceMotion(tester, onOption);

    expect(selectedOption(tester), autoOption);
    expect(pillRect(tester), optionRect(tester, autoOption));
    expect(_errorText, findsOneWidget);
    expect(isReducedAt(tester, _header), isFalse);
    expect(app.preferenceStore.containsKey(_key), isFalse);
  });

  testWidgets('AC-19: a failed remove puts On back, with its motion, and '
      'shows the error card', (tester) async {
    final app = await pumpDisplayMotion(tester, stored: true);
    app.preferenceStore.failWrites = true;

    await chooseReduceMotion(tester, autoOption);

    expect(selectedOption(tester), onOption);
    expect(_errorText, findsOneWidget);
    expect(isReducedAt(tester, _header), isTrue);
    expect(await app.preferenceStore.readBool(_key), isTrue);
  });
}
