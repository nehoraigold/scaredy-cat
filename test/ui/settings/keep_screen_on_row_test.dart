import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/keep_screen_on_row.dart';

import 'display_motion_harness.dart';
import 'keep_screen_on_harness.dart';

void main() {
  testWidgets('AC-1: Display & Motion shows a During the movie section with '
      'Keep screen on, off', (tester) async {
    await pumpDisplayMotion(tester);

    expect(
      find.widgetWithText(SectionHeading, DisplayMotionArea.duringMovieTitle),
      findsOneWidget,
    );
    expect(find.text(KeepScreenOnRow.title), findsOneWidget);
    expect(keepScreenOnValue(tester), isFalse);
  });

  testWidgets('AC-7: the help text names battery and light', (tester) async {
    await pumpDisplayMotion(tester);

    expect(
      KeepScreenOnRow.helpText,
      'Uses more battery and adds light in a dark theater',
    );
    expect(KeepScreenOnRow.helpText, contains('battery'));
    expect(KeepScreenOnRow.helpText, contains('light'));
    expect(find.text(KeepScreenOnRow.helpText), findsOneWidget);
  });

  testWidgets('AC-8: a tap flips the switch and chooses the new value', (
    tester,
  ) async {
    final app = await pumpDisplayMotion(tester);
    final preference = tester
        .element(find.byType(MaterialApp))
        .read<KeepScreenOnPreference>();

    await tapKeepScreenOn(tester);
    expect(keepScreenOnValue(tester), isTrue);
    expect(preference.choice, isTrue);
    expect(
      await app.preferenceStore.readBool(KeepScreenOnPreference.key),
      isTrue,
    );

    await tapKeepScreenOn(tester);
    expect(keepScreenOnValue(tester), isFalse);
    expect(preference.choice, isFalse);
  });

  testWidgets('the row reads its title, help text and state as one switch '
      'node', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDisplayMotion(tester);

    final node = tester.getSemantics(
      inKeepScreenOnRow(find.byType(SettingsRow)),
    );
    expect(node.label, '${KeepScreenOnRow.title}\n${KeepScreenOnRow.helpText}');
    expect(node, isSemantics(hasToggledState: true, isToggled: false));
    semantics.dispose();
  });
}
