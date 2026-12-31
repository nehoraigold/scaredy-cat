import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';

/// Everything that shows or is heard on both arrows.
List<Object> _arrows(WidgetTester tester) => [
  for (final (index, arrow) in [skipBack, skipForward].indexed) ...[
    tester.getRect(arrow),
    tester
        .widget<GlyphIcon>(
          find.descendant(of: arrow, matching: find.byType(GlyphIcon)),
        )
        .color,
    tester.getSemantics(arrow).label == skipLabels[index],
    isSkipEnabled(tester, arrow),
  ],
];

void main() {
  testWidgets('#505 AC-18: the bottom block reads back, play/pause, forward, '
      'with nothing else', (tester) async {
    final semantics = tester.ensureSemantics();
    await startTimerAt(tester, 10);

    final heard = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        '${node.label}${node.tooltip}',
    ];

    expect(heard.sublist(heard.indexOf(skipLabels.first)), [
      skipLabels.first,
      PlaybackControl.pauseLabel,
      skipLabels.last,
    ]);
    expect(heard, isNot(contains(skipNumber)));
    semantics.dispose();
  });

  testWidgets('#505 AC-20: the arrows are the same wherever the scares are and '
      'in both spoiler-free modes, and a tap says only the time', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final announced = recordAnnouncements(tester);
    final looks = <List<Object>>[];

    for (final spoilerFree in [false, true]) {
      final app = await startTimerAt(tester, 10, spoilerFree: spoilerFree);
      for (final (second, label) in [
        (10, PlaybackPhaseLabel.next),
        (25, PlaybackPhaseLabel.imminent),
        (100, PlaybackPhaseLabel.noMore),
      ]) {
        await tickToSecond(tester, app, second);
        expect(find.text(label), findsOneWidget);
        looks.add(_arrows(tester));
        announced.clear();
        await skipBy(tester, 5);
        expect(announced, [matches(RegExp(r'^Moved to 0:0\d:\d\d$'))]);
      }
      await app.unmount(tester);
    }

    for (final look in looks) {
      expect(look, looks.first);
    }
    semantics.dispose();
  });

  testWidgets('#505 AC-28: the arrows and the ring never move', (tester) async {
    final app = await startTimerAt(tester, 0);
    useSurface(tester, phone, textScale: 1);
    await tester.pumpAndSettle();
    List<Object> places() => [
      for (final part in [skipBack, skipForward, find.byType(TimerRing)])
        tester.getRect(part),
    ];
    final before = places();
    expect(skipStates(tester), [false, true]);

    await tapPlaybackControl(tester);
    expect(places(), before, reason: 'paused');
    await tapPlaybackControl(tester);
    for (final (second, label) in [
      (10, PlaybackPhaseLabel.next),
      (25, PlaybackPhaseLabel.imminent),
      (95, PlaybackPhaseLabel.noMore),
    ]) {
      await tickToSecond(tester, app, second);
      expect(find.text(label), findsOneWidget);
      expect(places(), before, reason: label);
    }
  });
}
