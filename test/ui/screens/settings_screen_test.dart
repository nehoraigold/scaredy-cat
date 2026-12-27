import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/caps_heading.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/status_card.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/settings/settings_sections.dart';

import 'settings_screen_harness.dart';

List<String> _headings(WidgetTester tester) => tester
    .widgetList<CapsHeading>(find.byType(CapsHeading))
    .map((heading) => heading.text)
    .toList();

void main() {
  testWidgets('AC-3: no sections shows the empty state and no card', (
    tester,
  ) async {
    await pumpSettingsScreen(tester, const []);

    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect(view.title, 'Nothing to adjust yet');
    expect(view.detail, 'Settings will appear here as they are added.');
    expect(view.leading, isNull);
    expect(view.action, isNull);
    expect(find.byType(StatusCard), findsNothing);
    expect(find.text(SettingsScreen.heading), findsOneWidget);
  });

  // #108 added the first real section.
  test('AC-4: production ships the While watching section', () {
    expect(
      [for (final section in settingsSections) section.title],
      ['While watching'],
    );
  });

  testWidgets('AC-4: two sections show their headings and rows in order', (
    tester,
  ) async {
    await pumpSettingsScreen(tester, [
      sampleSection('Alerts', rowCount: 2),
      sampleSection('Appearance'),
    ]);

    expect(find.byType(StatusView), findsNothing);
    expect(_headings(tester), ['Alerts', 'Appearance']);
    expect(find.text('ALERTS'), findsOneWidget);
    final rowTops = [
      'Alerts row 1',
      'Alerts row 2',
      'Appearance row 1',
    ].map((title) => tester.getTopLeft(find.text(title)).dy).toList();
    expect(rowTops, orderedEquals([...rowTops]..sort()));
  });

  testWidgets('AC-4: a third entry adds a third section', (tester) async {
    await pumpSettingsScreen(tester, [
      sampleSection('One'),
      sampleSection('Two'),
      sampleSection('Three'),
    ]);

    expect(find.byType(SectionHeading), findsNWidgets(3));
    expect(find.text('Three row 1'), findsOneWidget);
  });

  testWidgets('AC-11: the screen and section headings are headers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpSettingsScreen(tester, [sampleSection('Alerts')]);

    for (final text in [SettingsScreen.heading, 'ALERTS']) {
      expect(tester.getSemantics(find.text(text)), isSemantics(isHeader: true));
    }
    semantics.dispose();
  });

  testWidgets('E-4: a section with no rows shows its heading', (tester) async {
    await pumpSettingsScreen(tester, [
      const SettingsSection(title: 'Empty', rows: []),
    ]);

    expect(tester.takeException(), isNull);
    expect(find.text('EMPTY'), findsOneWidget);
    expect(find.byType(StatusView), findsNothing);
  });

  testWidgets('E-5: no Settings copy mentions a movie or a scare', (
    tester,
  ) async {
    await pumpSettingsScreen(tester, const []);

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data!.toLowerCase());
    for (final text in texts) {
      expect(text, isNot(contains('scare')));
      expect(text, isNot(contains('movie')));
    }
  });
}
