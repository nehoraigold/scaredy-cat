import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings_row.dart';
import 'package:scaredy_cat/ui/components/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'component_harness.dart';

const _title = 'Example setting';
const _help = 'One line of muted help text';
const _longTitle =
    'A very long setting title that has to wrap onto more than one line';

/// Pumps a switch row that starts at [value] and records every change.
Future<List<bool>> _pumpRow(
  WidgetTester tester, {
  bool value = false,
  String title = _title,
  String? helpText = _help,
  double textScale = 1.0,
}) async {
  final changes = <bool>[];
  await pumpComponent(
    tester,
    SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: value,
      onChanged: changes.add,
    ),
    textScale: textScale,
  );
  return changes;
}

void main() {
  testWidgets('AC-9: a tap on the row body turns it on, once', (tester) async {
    final changes = await _pumpRow(tester);

    await tester.tap(find.text(_title));

    expect(changes, [true]);
  });

  testWidgets('AC-9: a tap on the switch itself turns it on, once', (
    tester,
  ) async {
    final changes = await _pumpRow(tester);

    await tester.tap(find.byType(Switch));

    expect(changes, [true]);
  });

  testWidgets('AC-9: a tap on a row that is on turns it off', (tester) async {
    final changes = await _pumpRow(tester, value: true);

    await tester.tap(find.text(_title));

    expect(changes, [false]);
  });

  for (final helpText in [_help, null]) {
    testWidgets('AC-10: the row is at least settingsRowHeight high, '
        '${helpText == null ? 'without' : 'with'} help text', (tester) async {
      await _pumpRow(tester, helpText: helpText);

      expect(
        tester.getSize(find.byType(SettingsRow)).height,
        greaterThanOrEqualTo(AppSizes.settingsRowHeight),
      );
    });
  }

  testWidgets('AC-10: a long title at 2x wraps and grows, unclipped', (
    tester,
  ) async {
    await _pumpRow(tester, title: _longTitle, textScale: 2);

    expect(tester.takeException(), isNull);
    final row = tester.getRect(find.byType(SettingsRow));
    final title = tester.getRect(find.text(_longTitle));
    expect(title.height, greaterThan(2 * 18 * 2 - 1), reason: 'two lines');
    expect(row.contains(title.topLeft), isTrue);
    expect(row.contains(title.bottomRight - const Offset(1, 1)), isTrue);
    expect(row.height, greaterThan(AppSizes.settingsRowHeight));
  });

  testWidgets('AC-11: one node reads title, help text and the toggle', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester, value: true);

    final node = tester.getSemantics(find.byType(SettingsRow));
    expect(node.label, '$_title\n$_help');
    expect(node, isSemantics(hasToggledState: true, isToggled: true));
    expect(tester.getSemantics(find.byType(Switch)), same(node));
    semantics.dispose();
  });

  testWidgets('AC-11: without help text the node has the title and state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester, helpText: null);

    final node = tester.getSemantics(find.byType(SettingsRow));
    expect(node.label, _title);
    expect(node, isSemantics(hasToggledState: true, isToggled: false));
    semantics.dispose();
  });

  testWidgets('E-2: five quick taps give five alternating changes', (
    tester,
  ) async {
    var value = false;
    final changes = <bool>[];
    await pumpComponent(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SettingsSwitchRow(
          title: _title,
          value: value,
          onChanged: (next) => setState(() {
            changes.add(next);
            value = next;
          }),
        ),
      ),
    );

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(find.text(_title));
      await tester.pump();
    }

    expect(tester.takeException(), isNull);
    expect(changes, [true, false, true, false, true]);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });
}
