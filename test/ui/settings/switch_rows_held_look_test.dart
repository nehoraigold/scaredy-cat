import 'package:flutter_test/flutter_test.dart';

import '../press_look_probe.dart';
import 'shipped_switch_row.dart';

const _acceptanceCases = {'title': 'AC-1', 'switch': 'AC-2', 'padding': 'AC-2'};

void main() {
  for (final row in ShippedSwitchRow.values) {
    for (final MapEntry(key: spot, value: id) in _acceptanceCases.entries) {
      for (final isOn in [false, true]) {
        testWidgets('#470 $id: ${row.title}, ${isOn ? 'on' : 'off'}, looks the '
            'same as at rest while its $spot is held', (tester) async {
          await row.open(tester, stored: isOn);
          final atRest = await paintedPixels(tester, row.finder);

          final press = await holdAt(tester, row.spots(tester)[spot]!);

          expect(await looksLike(tester, row.finder, atRest), isTrue);
          expect(row.value(tester), isOn, reason: 'no flip while held');
          await release(tester, press);
          expect(row.value(tester), !isOn, reason: 'the press was on the row');
        });
      }
    }
  }
}
