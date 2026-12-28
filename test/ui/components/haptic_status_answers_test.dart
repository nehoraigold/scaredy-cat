import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/haptic_check_status.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/secondary_action_size.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

import 'component_harness.dart';

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(OutlinedButton));

final _felt = _button(HapticStatusCard.feltLabel);
final _notFelt = _button(HapticStatusCard.notFeltLabel);

Future<void> _pumpSent(WidgetTester tester, {double textScale = 1}) =>
    pumpComponent(
      tester,
      HapticStatusCard(
        status: HapticCheckStatus.sent,
        onFelt: () {},
        onNotFelt: () {},
      ),
      textScale: textScale,
    );

void main() {
  testWidgets('#254 AC-6: two equal in-card buttons, 48 high, capsule, 8 '
      'apart, and no TextButton', (tester) async {
    await _pumpSent(tester);
    final buttons = tester.widgetList<SecondaryActionButton>(
      find.byType(SecondaryActionButton),
    );
    final shape =
        tester.widget<OutlinedButton>(_felt).style?.shape?.resolve({})
            as RoundedRectangleBorder?;

    expect(buttons.map((button) => button.size), [
      SecondaryActionSize.inCard,
      SecondaryActionSize.inCard,
    ]);
    expect(find.byType(TextButton), findsNothing);
    expect(tester.getSize(_felt), tester.getSize(_notFelt));
    expect(tester.getSize(_felt).height, 48);
    expect(shape?.borderRadius, BorderRadius.circular(AppRadius.capsule));
    expect(tester.getTopLeft(_notFelt).dx - tester.getTopRight(_felt).dx, 8);
  });

  testWidgets('#254 E-5: at 2x text the answers grow past 48, stay equal '
      'width and do not overflow', (tester) async {
    await _pumpSent(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_felt).width, tester.getSize(_notFelt).width);
    expect(tester.getSize(_felt).height, greaterThan(48));
    expect(tester.getSize(_notFelt).height, greaterThan(48));
  });
}
