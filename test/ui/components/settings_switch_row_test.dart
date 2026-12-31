import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'component_harness.dart';

const _title = 'Example setting';
const _help = 'One line of muted help text';
const _longTitle =
    'A very long setting title that has to wrap onto more than one line';
const _longHelp =
    'A long line of help text that explains the setting in some detail';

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

final _row = find.byType(SettingsRow);

void main() {
  final tapTargets = <String, Offset Function(WidgetTester)>{
    'the switch': (tester) => tester.getCenter(find.byType(SettingsSwitch)),
    'the title': (tester) => tester.getCenter(find.text(_title)),
    'the row padding': (tester) => tester.getTopLeft(_row) + const Offset(6, 6),
  };
  for (final MapEntry(key: name, value: target) in tapTargets.entries) {
    testWidgets('AC-14: a tap on $name turns the row on, once', (tester) async {
      final changes = await _pumpRow(tester);

      await tester.tapAt(target(tester));

      expect(changes, [true]);
    });
  }

  testWidgets('AC-14: a tap on a row that is on turns it off', (tester) async {
    final changes = await _pumpRow(tester, value: true);

    await tester.tap(find.text(_title));

    expect(changes, [false]);
  });

  testWidgets('AC-17: one node reads title, help text, toggle and tap', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester, value: true);

    final node = tester.getSemantics(_row);
    expect(node.label, '$_title\n$_help');
    expect(
      node,
      isSemantics(hasToggledState: true, isToggled: true, hasTapAction: true),
    );
    expect(tester.getSemantics(find.byType(SettingsSwitch)), same(node));
    semantics.dispose();
  });

  testWidgets('AC-17: without help text the node has the title and state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpRow(tester, helpText: null);

    final node = tester.getSemantics(_row);
    expect(node.label, _title);
    expect(node, isSemantics(hasToggledState: true, isToggled: false));
    semantics.dispose();
  });

  testWidgets('E-1: long text at 2x wraps and grows, the switch stays fixed '
      'and centered', (tester) async {
    // Short enough for the 640-high test surface in the wide test font.
    const title = 'A long setting title';
    await _pumpRow(tester, title: title, textScale: 2);

    expect(tester.takeException(), isNull);
    final row = tester.getRect(_row);
    final titleRect = tester.getRect(find.text(title));
    final toggle = tester.getRect(find.byType(SettingsSwitch));
    expect(titleRect.height, greaterThan(2 * 20 * 2 - 1), reason: 'two lines');
    expect(row.height, greaterThan(AppSizes.settingRowHeight));
    expect(toggle.size, AppSizes.switchTrack);
    expect(toggle.center.dy, moreOrLessEquals(row.center.dy));
  });

  testWidgets('E-2: at 320 wide the longest help text fits', (tester) async {
    await _pumpRow(tester, title: _longTitle, helpText: _longHelp);
    tester.view.physicalSize = const Size(320, 640);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_row).width, 320);
    expect(
      tester.getRect(find.byType(SettingsSwitch)).right,
      lessThanOrEqualTo(320 - 18),
    );
  });

  testWidgets('E-5: five quick taps give five alternating changes', (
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
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(changes, [true, false, true, false, true]);
    expect(
      tester.widget<SettingsSwitch>(find.byType(SettingsSwitch)).value,
      isTrue,
    );
  });
}
