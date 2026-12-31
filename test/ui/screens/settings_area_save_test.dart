import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/sample_setting.dart';
import '../find_glyph.dart';
import 'settings_screen_harness.dart';

final _errorText = SettingsSaveErrorCard.message.text;

/// A menu of area A, whose one row is [setting], and a plain area B.
SettingsMenu _menu(SampleSetting setting) => SettingsMenu([
  sampleArea(
    'A',
    sections: [
      SettingsSection(rows: [(_) => SampleSettingRow(setting)]),
    ],
  ),
  sampleArea('B'),
]);

SampleSetting _setting({bool failWrites = false}) {
  final setting = SampleSetting(
    InMemoryPreferenceStore()..failWrites = failWrites,
  );
  addTearDown(setting.dispose);
  return setting;
}

bool _switchValue(WidgetTester tester) =>
    tester.widget<SettingsSwitch>(find.byType(SettingsSwitch)).value;

Future<void> _toggle(WidgetTester tester) async {
  await tester.tap(find.text(SampleSettingRow.title));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-11, #203 AC-16: a failed write moves the switch, reverts '
      'it, and fades the card in on the area', (tester) async {
    final setting = _setting(failWrites: true);
    final seen = <bool>[];
    setting.addListener(() => seen.add(setting.isOn));
    await pumpSettings(tester, _menu(setting));
    await openArea(tester, 'A');

    await tester.tap(find.text(SampleSettingRow.title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(_errorText), findsOneWidget, reason: 'fading in');
    await tester.pumpAndSettle();

    expect(seen, [true, false]);
    expect(_switchValue(tester), isFalse);
    expect(find.text(_errorText), findsOneWidget);
  });

  testWidgets('AC-11, #254 AC-10: the card is a warning above the sections', (
    tester,
  ) async {
    await pumpSettings(tester, _menu(_setting(failWrites: true)));
    await openArea(tester, 'A');
    await _toggle(tester);
    final scheme = Theme.of(tester.element(find.byType(StatusCard)))
        .colorScheme;

    expect(
      tester.widget<GlyphIcon>(findGlyph(AppGlyph.scareWarning)).color,
      scheme.error,
    );
    expect(
      find.descendant(
        of: find.byType(StatusCard),
        matching: find.byType(AppCard),
      ),
      findsOneWidget,
    );
    expect(
      tester.getBottomLeft(find.byType(StatusCard)).dy,
      lessThan(tester.getTopLeft(find.text(SampleSettingRow.title)).dy),
    );
  });

  testWidgets('#203 AC-15: a working write keeps the new value and shows no '
      'card', (tester) async {
    await pumpSettings(tester, _menu(_setting()));
    await openArea(tester, 'A');

    await _toggle(tester);

    expect(_switchValue(tester), isTrue);
    expect(find.text(_errorText), findsNothing);
  });

  testWidgets('AC-12: an error from area A is cleared before area B opens', (
    tester,
  ) async {
    final app = await pumpSettings(tester, _menu(_setting(failWrites: true)));
    await openArea(tester, 'A');
    await _toggle(tester);
    expect(find.text(_errorText), findsOneWidget);
    await app.systemBack(tester);
    expect(saveStatusOf(tester).hasFailed, isTrue);

    await openArea(tester, 'B');

    expect(saveStatusOf(tester).hasFailed, isFalse);
    expect(find.text(_errorText), findsNothing);
  });

  testWidgets('E-8: rapid toggles with a failing store revert in order, and '
      'the next working save clears the card', (tester) async {
    final store = InMemoryPreferenceStore()..failWrites = true;
    final setting = SampleSetting(store);
    addTearDown(setting.dispose);
    final seen = <bool>[];
    setting.addListener(() => seen.add(setting.isOn));
    await pumpSettings(tester, _menu(setting));
    await openArea(tester, 'A');

    await tester.tap(find.text(SampleSettingRow.title));
    await tester.pump();
    await tester.tap(find.text(SampleSettingRow.title));
    await tester.pumpAndSettle();
    expect(seen, [true, false, true, false]);
    expect(_switchValue(tester), isFalse);
    expect(find.text(_errorText), findsOneWidget);

    store.failWrites = false;
    await _toggle(tester);

    expect(_switchValue(tester), isTrue);
    expect(find.text(_errorText), findsNothing);
  });

  testWidgets('AC-14 (#71): with reduce-motion the card changes at once', (
    tester,
  ) async {
    useReduceMotion(tester);
    await pumpSettings(tester, _menu(_setting()));
    await openArea(tester, 'A');
    final status = saveStatusOf(tester);

    await failSave(status);
    await tester.pump();
    expect(find.text(_errorText), findsOneWidget);
    await status.save(() async {});
    await tester.pump();

    expect(find.text(_errorText), findsNothing);
  });
}
