import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/collapsible_section.dart';

import 'component_harness.dart';

const _title = 'Jump scares';
const _content = 'Section content';

Future<void> _pump(WidgetTester tester, {required bool initiallyExpanded}) =>
    pumpComponent(
      tester,
      CollapsibleSection(
        title: _title,
        initiallyExpanded: initiallyExpanded,
        child: const Text(_content),
      ),
    );

void main() {
  testWidgets('AC-43: collapsed shows the title and chevron, not the child', (
    tester,
  ) async {
    await _pump(tester, initiallyExpanded: false);

    expect(find.text(_title), findsOneWidget);
    expect(find.byIcon(CollapsibleSection.collapsedIcon), findsOneWidget);
    expect(find.text(_content), findsNothing);
  });

  testWidgets('AC-43: initiallyExpanded shows the child and the up chevron', (
    tester,
  ) async {
    await _pump(tester, initiallyExpanded: true);

    expect(find.text(_content), findsOneWidget);
    expect(find.byIcon(CollapsibleSection.expandedIcon), findsOneWidget);
  });

  testWidgets('AC-43: a header tap toggles the child in and out of the tree', (
    tester,
  ) async {
    await _pump(tester, initiallyExpanded: false);

    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text(_content), findsOneWidget);

    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();
    expect(find.text(_content), findsNothing);
  });

  testWidgets('AC-50: a double tap ends where it started, with no error', (
    tester,
  ) async {
    await _pump(tester, initiallyExpanded: false);

    await tester.tap(find.text(_title));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.text(_title));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(_content), findsNothing);
    expect(find.byIcon(CollapsibleSection.collapsedIcon), findsOneWidget);
  });

  testWidgets('the header is at least 56 high and makes no tap sound', (
    tester,
  ) async {
    await _pump(tester, initiallyExpanded: false);

    final header = find.byType(ListTile);
    expect(tester.getSize(header).height, greaterThanOrEqualTo(56));
    expect(tester.widget<ListTile>(header).enableFeedback, isFalse);
  });
}
