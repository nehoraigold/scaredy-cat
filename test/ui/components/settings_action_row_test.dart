import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_action_row.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

const _title = 'Test background warning';
const _help = 'Not tested yet';

void main() {
  testWidgets('AC-41: heard as one button with its title and help text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      SettingsActionRow(title: _title, helpText: _help, onTap: () {}),
    );

    expect(
      tester.getSemantics(find.byType(SettingsActionRow)),
      isSemantics(label: '$_title, $_help', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-41: shows the title, help text and chevron, and a tap '
      'calls onTap', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      SettingsActionRow(title: _title, helpText: _help, onTap: () => taps++),
    );

    expect(find.text(_title), findsOneWidget);
    expect(find.text(_help), findsOneWidget);
    expect(findGlyph(AppGlyph.rowChevron), findsOneWidget);
    await tester.tap(find.text(_title));
    expect(taps, 1);
  });

  testWidgets('without help text it is heard as the title alone', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, SettingsActionRow(title: _title, onTap: () {}));

    expect(
      tester.getSemantics(find.byType(SettingsActionRow)),
      isSemantics(label: _title, isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
