import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_setting_row.dart';

import '../app_harness.dart';

const _key = ScareVisibilitySettings.spoilerFreeKey;

final _row = find.byType(SpoilerFreeSettingRow);

Future<AppHarness> _openSettings(WidgetTester tester, {bool? stored}) async {
  final app = AppHarness(const []);
  if (stored != null) {
    await app.preferenceStore.writeBool(_key, value: stored);
  }
  await app.pump(tester);
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
  return app;
}

bool _switchValue(WidgetTester tester) => tester
    .widget<Switch>(find.descendant(of: _row, matching: find.byType(Switch)))
    .value;

/// Taps the row's title, away from the switch itself.
Future<void> _tapRow(WidgetTester tester) async {
  await tester.tap(find.text(SpoilerFreeSettingRow.title));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-10: a fresh store shows the row ON with its help text', (
    tester,
  ) async {
    await _openSettings(tester);

    expect(find.text(SpoilerFreeSettingRow.title), findsOneWidget);
    expect(find.text(SpoilerFreeSettingRow.helpText), findsOneWidget);
    expect(_switchValue(tester), isTrue);
  });

  testWidgets('AC-11: a tap on the row flips it and saves each time', (
    tester,
  ) async {
    final app = await _openSettings(tester);

    await _tapRow(tester);
    expect(_switchValue(tester), isFalse);
    expect(await app.preferenceStore.readBool(_key), isFalse);

    await _tapRow(tester);
    expect(_switchValue(tester), isTrue);
    expect(await app.preferenceStore.readBool(_key), isTrue);
  });

  testWidgets('AC-12: a stored false opens with the switch OFF', (
    tester,
  ) async {
    await _openSettings(tester, stored: false);

    expect(_switchValue(tester), isFalse);
  });

  testWidgets('AC-13: a failed write puts the switch back and shows the card', (
    tester,
  ) async {
    final app = await _openSettings(tester);
    app.preferenceStore.failWrites = true;

    await _tapRow(tester);

    expect(tester.takeException(), isNull);
    expect(_switchValue(tester), isTrue);
    expect(find.text(SettingsSaveErrorCard.message.text), findsOneWidget);
  });

  testWidgets('AC-14: one node with label, toggled state and hint; 72 high', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openSettings(tester);

    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp(SpoilerFreeSettingRow.title)),
    );
    expect(node.label, contains(SpoilerFreeSettingRow.title));
    expect(
      '${node.label} ${node.hint}',
      contains(SpoilerFreeSettingRow.helpText),
    );
    expect(node.flagsCollection.isToggled, isNotNull);
    expect(tester.getSize(_row).height, greaterThanOrEqualTo(72));
    semantics.dispose();
  });

  testWidgets('AC-50: ten quick toggles end with the switch matching the '
      'store', (tester) async {
    final app = await _openSettings(tester);

    for (var i = 0; i < 10; i++) {
      await tester.tap(find.text(SpoilerFreeSettingRow.title));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_switchValue(tester), isTrue);
    expect(await app.preferenceStore.readBool(_key), isTrue);
  });
}
