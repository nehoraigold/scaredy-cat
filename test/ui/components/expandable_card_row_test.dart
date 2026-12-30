import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/expandable_card_row.dart';

import 'component_harness.dart';

const _label = 'Focus is on';
const _body = 'Turn Focus off.';

Widget _row() => ExpandableCardRow(
  semanticsLabel: _label,
  header: (chevron) => SizedBox(
    height: 56,
    child: Row(
      children: [
        const Expanded(child: Text(_label)),
        chevron,
      ],
    ),
  ),
  body: const SizedBox(height: 300, child: Text(_body)),
);

Future<void> _tap(WidgetTester tester) async {
  await tester.tap(find.text(_label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-40: starts closed, a tap opens it and another closes it', (
    tester,
  ) async {
    await pumpComponent(tester, _row());
    expect(find.text(_body), findsNothing);

    await _tap(tester);
    expect(find.text(_body), findsOneWidget);

    await _tap(tester);
    expect(find.text(_body), findsNothing);
  });

  testWidgets('AC-40: heard as one button with its label and expanded state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, _row());
    final header = find.bySemanticsLabel(_label);

    expect(
      tester.getSemantics(header),
      isSemantics(
        label: _label,
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
      ),
    );
    await _tap(tester);
    expect(
      tester.getSemantics(header),
      isSemantics(
        label: _label,
        isButton: true,
        hasExpandedState: true,
        isExpanded: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('AC-40: once fully open, it scrolls itself into view', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpComponent(
      tester,
      SizedBox(
        height: 640,
        child: SingleChildScrollView(
          controller: controller,
          child: Column(children: [const SizedBox(height: 560), _row()]),
        ),
      ),
    );

    await _tap(tester);

    expect(controller.offset, greaterThan(0));
    expect(tester.getBottomLeft(find.text(_body)).dy, lessThanOrEqualTo(640));
  });
}
