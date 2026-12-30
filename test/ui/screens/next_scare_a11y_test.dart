import 'package:flutter_test/flutter_test.dart';

import '../record_platform_messages.dart';
import 'next_scare_harness.dart';

/// What a screen reader reads on the screen, in its order.
List<String> _heard(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.label,
];

void main() {
  testWidgets('#108 AC-27: off, the type is heard after the readout and '
      'before the description', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startTimerAt(tester, 10);

    for (final (second, type, description) in [
      (10, 'Minor scare', doorSlams),
      (40, 'Major scare', ghostInMirror),
    ]) {
      await tickToSecond(tester, app, second);
      final heard = _heard(tester);
      final elapsed = heard.indexOf('Elapsed 0:00:$second');

      expect(elapsed, isNonNegative);
      expect(heard.sublist(elapsed + 1, elapsed + 3), [type, description]);
    }
    semantics.dispose();
  });

  testWidgets('#108 AC-27: on, only the type is in the semantics tree', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await startTimerAt(tester, 10, spoilerFree: true);

    expect(_heard(tester), contains('Minor scare'));
    expect(find.semantics.byLabel(RegExp(doorSlams)), findsNothing);
    expect(find.text(doorSlams, skipOffstage: false), findsNothing);
    semantics.dispose();
  });

  testWidgets('#108 AC-28: a new next scare is never announced', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final announced = recordAnnouncements(tester);
    final app = await startTimerAt(tester, 10);
    announced.clear();

    await tickToSecond(tester, app, 40);

    expect(announced, isEmpty);
    for (final label in ['Major scare', ghostInMirror]) {
      expect(
        find.semantics.byLabel(label).evaluate().single,
        isSemantics(label: label, isLiveRegion: false),
      );
    }
    semantics.dispose();
  });
}
