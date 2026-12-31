import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../record_platform_messages.dart';
import 'now_playing_bar_harness.dart';

Iterable<SemanticsNode> _ancestorsOf(SemanticsNode node) sync* {
  for (var parent = node.parent; parent != null; parent = parent.parent) {
    yield parent;
  }
}

void main() {
  testWidgets('AC-12, #252 AC-7: the bar is a button node with the full '
      'label, with the toggle a separate button inside it', (tester) async {
    final semantics = tester.ensureSemantics();
    var opens = 0;
    var toggles = 0;
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      onTap: () => opens++,
      onToggle: () => toggles++,
    );

    final bar = tester.getSemantics(find.bySemanticsLabel(playingLabel));
    final toggle = tester.getSemantics(find.bySemanticsLabel('Pause movie'));
    final buttonNode = isSemantics(
      isButton: true,
      hasTapAction: true,
      isLiveRegion: false,
    );
    expect(bar, buttonNode);
    expect(toggle, buttonNode);
    expect(_ancestorsOf(toggle), contains(same(bar)));
    expect(bar.label, isNot(contains('Pause movie')));
    expect(bar.label, isNot(contains('Resume movie')));
    expect(find.bySemanticsLabel(barTitle), findsNothing);
    expect(find.bySemanticsLabel('02:05'), findsNothing);

    tester.semantics.tap(find.semantics.byLabel('Pause movie'));
    tester.semantics.tap(find.semantics.byLabel(playingLabel));
    expect((toggles, opens), (1, 1));
    semantics.dispose();
  });

  testWidgets('AC-12: paused keeps the frozen time in the label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.paused, secondsLeft(125));
    expect(
      find.bySemanticsLabel(
        'Now playing: $barTitle. Paused, 2 minutes 5 seconds. '
        'Opens the movie.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-12: states without a time leave it out of the label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.paused, null);
    expect(
      find.bySemanticsLabel('Now playing: $barTitle. Paused. Opens the movie.'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-12: only a label change is announced', (tester) async {
    final announced = recordAnnouncements(tester);
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(12));

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(11));
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(10));
    expect(announced, isEmpty);

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(9));
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(8));
    expect(announced, ['Jump scare now']);
  });
}
