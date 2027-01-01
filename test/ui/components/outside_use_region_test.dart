import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/outside_use_region.dart';

import '../activate.dart';

const _custom = CustomSemanticsAction(label: 'custom');

final _outside = find.semantics.byLabel('outside');

/// The actions that `TapRegion` doesn't hear, with their arguments.
final _unheardByTapRegion = [
  (SemanticsAction.increase, null),
  (SemanticsAction.decrease, null),
  (SemanticsAction.customAction, CustomSemanticsAction.getIdentifier(_custom)),
];

/// A node with every action the region reacts to.
Widget _control() => Semantics(
  container: true,
  label: 'outside',
  value: '1',
  increasedValue: '2',
  decreasedValue: '0',
  onTap: () {},
  onIncrease: () {},
  onDecrease: () {},
  customSemanticsActions: {_custom: () {}},
  child: const SizedBox.square(dimension: 48),
);

/// Counts the outside uses of a region that is above [_control].
class _Screen {
  int outsideUses = 0;

  Future<void> pump(
    WidgetTester tester, {
    bool isOpen = true,
    bool hasRegion = true,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            if (hasRegion) _region(isOpen: isOpen),
            _control(),
          ],
        ),
      ),
    ),
  );

  Widget _region({required bool isOpen}) => OutsideUseRegion(
    isOpen: isOpen,
    groupId: #group,
    onOutsideUse: () => outsideUses++,
    child: const SizedBox.square(dimension: 48),
  );
}

Future<void> _sendUnheard(WidgetTester tester) async {
  for (final (action, arguments) in _unheardByTapRegion) {
    await activate(tester, _outside, action, arguments: arguments);
  }
}

void main() {
  for (final (action, arguments) in [
    ..._unheardByTapRegion,
    (SemanticsAction.tap, null),
  ]) {
    testWidgets('AC-12: ${action.name} outside an open region is one outside '
        'use each time, and none once closed', (tester) async {
      final screen = _Screen();
      await screen.pump(tester);

      await activate(tester, _outside, action, arguments: arguments);
      expect(screen.outsideUses, 1);
      await activate(tester, _outside, action, arguments: arguments);
      expect(screen.outsideUses, 2);

      await screen.pump(tester, isOpen: false);
      await activate(tester, _outside, action, arguments: arguments);
      expect(screen.outsideUses, 2);
    });
  }

  testWidgets('AC-13: actions on a modal route above are no outside use', (
    tester,
  ) async {
    final screen = _Screen();
    await screen.pump(tester);
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(OutsideUseRegion)),
        builder: (_) => Dialog(child: _control()),
      ),
    );
    await tester.pumpAndSettle();

    await _sendUnheard(tester);

    expect(screen.outsideUses, 0);
  });

  testWidgets('AC-13: a removed region hears nothing', (tester) async {
    final screen = _Screen();
    await screen.pump(tester);
    await screen.pump(tester, hasRegion: false);

    await _sendUnheard(tester);

    expect(screen.outsideUses, 0);
    expect(tester.takeException(), isNull);
  });
}
