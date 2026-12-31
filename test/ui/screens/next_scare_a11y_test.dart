import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'next_scare_harness.dart';

/// What a screen reader reads between the header and the controls, in its
/// order.
List<String> _heardOnDial(WidgetTester tester) {
  final heard = [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      node.label,
  ];
  return heard.sublist(
    heard.indexOf(TimerRing.semanticsLabel),
    heard.indexOf(skipLabels.first),
  );
}

void main() {
  testWidgets('#108 AC-27, #460 AC-26: off, the ring is heard first, then '
      'the type, the readout and the description', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startTimerAt(tester, 10);

    for (final (second, type, description) in [
      (10, 'Minor scare', doorSlams),
      (40, 'Major scare', ghostInMirror),
    ]) {
      await tickToSecond(tester, app, second);

      expect(_heardOnDial(tester), [
        TimerRing.semanticsLabel,
        type,
        PlaybackPhaseLabel.next,
        '20 seconds to the next scare',
        'Elapsed 0:00:$second',
        description,
      ]);
    }
    semantics.dispose();
  });

  testWidgets('#108 AC-27, #460 AC-26: on, the same is heard without the '
      'description, which is nowhere in the tree', (tester) async {
    final semantics = tester.ensureSemantics();
    await startTimerAt(tester, 10, spoilerFree: true);

    expect(_heardOnDial(tester), [
      TimerRing.semanticsLabel,
      'Minor scare',
      PlaybackPhaseLabel.next,
      '20 seconds to the next scare',
      'Elapsed 0:00:10',
    ]);
    expect(find.semantics.byLabel(RegExp(doorSlams)), findsNothing);
    expect(find.text(doorSlams, skipOffstage: false), findsNothing);
    semantics.dispose();
  });

  testWidgets('#108 AC-28, #460 AC-27: a new next scare is never announced', (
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
