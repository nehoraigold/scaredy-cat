import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/settings_switch.dart';
import 'package:scaredy_cat/ui/components/status_card.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/sample_setting.dart';
import '../find_glyph.dart';
import 'settings_screen_harness.dart';

final _errorText = SettingsSaveErrorCard.message.text;

final _sampleSection = SettingsSection(
  title: 'Sample',
  rows: [(_) => const SampleSettingRow()],
);

SettingsSaveStatus _status() {
  final status = SettingsSaveStatus();
  addTearDown(status.dispose);
  return status;
}

Future<void> _fail(SettingsSaveStatus status) =>
    status.save(() async => throw const PreferenceWriteFailure());

bool _switchValue(WidgetTester tester) =>
    tester.widget<SettingsSwitch>(find.byType(SettingsSwitch)).value;

void main() {
  testWidgets('AC-14, #254 AC-10: a failed save shows the warning card above '
      'the sections', (tester) async {
    final status = _status();
    await _fail(status);
    await pumpSettingsScreen(tester, [sampleSection('Alerts')], status: status);
    final scheme = Theme.of(tester.element(find.byType(StatusCard)))
        .colorScheme;

    expect(find.text(_errorText), findsOneWidget);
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
      lessThan(tester.getTopLeft(find.text('Alerts')).dy),
    );
  });

  testWidgets('AC-14: a successful save fades the card out', (tester) async {
    final status = _status();
    await _fail(status);
    await pumpSettingsScreen(tester, [sampleSection('Alerts')], status: status);

    await status.save(() async {});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(_errorText), findsOneWidget, reason: 'still fading');
    await tester.pumpAndSettle();

    expect(find.text(_errorText), findsNothing);
  });

  testWidgets('AC-14: with reduce-motion the card changes at once', (
    tester,
  ) async {
    final status = _status();
    await pumpSettingsScreen(
      tester,
      [sampleSection('Alerts')],
      status: status,
      reduceMotion: true,
    );

    await _fail(status);
    await tester.pump();
    expect(find.text(_errorText), findsOneWidget);
    await status.save(() async {});
    await tester.pump();

    expect(find.text(_errorText), findsNothing);
  });

  testWidgets('AC-15, #203 AC-16: a failed write moves the switch, reverts it, '
      'and shows the card', (tester) async {
    final store = InMemoryPreferenceStore()..failWrites = true;
    final setting = SampleSetting(store);
    addTearDown(setting.dispose);
    final seen = <bool>[];
    setting.addListener(() => seen.add(setting.isOn));
    await pumpSettingsScreen(tester, [_sampleSection], setting: setting);

    await tester.tap(find.text(SampleSettingRow.title));
    await tester.pumpAndSettle();

    expect(seen, [true, false]);
    expect(_switchValue(tester), isFalse);
    expect(find.text(_errorText), findsOneWidget);
  });

  testWidgets('#203 AC-15: a working write keeps the new value and shows '
      'no card', (tester) async {
    final setting = SampleSetting(InMemoryPreferenceStore());
    addTearDown(setting.dispose);
    await pumpSettingsScreen(tester, [_sampleSection], setting: setting);

    await tester.tap(find.text(SampleSettingRow.title));
    await tester.pumpAndSettle();

    expect(_switchValue(tester), isTrue);
    expect(find.text(_errorText), findsNothing);
  });
}
