import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import 'now_playing_bar_harness.dart';

const _openLabel = 'Opens the movie.';

Iterable<SemanticsNode> _tapNodes() =>
    find.semantics.byAction(SemanticsAction.tap).evaluate();

Iterable<String> _tapLabels() => _tapNodes().map((node) => node.label);

void main() {
  testWidgets('#282 AC-4: a semantics tap on the bar opens the movie only, '
      'and one on the toggle toggles only', (tester) async {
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
    final bar = find.semantics.byPredicate(
      (node) => node.label.endsWith(_openLabel),
    );

    tester.semantics.tap(bar);
    expect((opens, toggles), (1, 0));
    tester.semantics.tap(find.semantics.byLabel('Pause movie'));
    expect((opens, toggles), (1, 1));
    tester.semantics.tap(bar);
    expect((opens, toggles), (2, 1));
    semantics.dispose();
  });

  testWidgets('#282 AC-5: finished has one labeled tap node and meets the '
      'label guideline', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.finished, null);
    await tester.pumpAndSettle();

    expect(find.semantics.byLabel('Pause movie'), findsNothing);
    expect(find.semantics.byLabel('Resume movie'), findsNothing);
    expect(_tapLabels(), [endsWith(_openLabel)]);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('#282 AC-6: playing has exactly two tap nodes, the bar and the '
      'toggle, both labeled', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));

    expect(
      _tapLabels(),
      unorderedEquals([endsWith(_openLabel), 'Pause movie']),
    );
    semantics.dispose();
  });

  for (final MapEntry(key: name, value: key) in {
    'Enter': LogicalKeyboardKey.enter,
    'Space': LogicalKeyboardKey.space,
  }.entries) {
    testWidgets('#282 AC-7: $name on the focused bar opens the '
        'movie once', (tester) async {
      var opens = 0;
      await pumpBar(
        tester,
        PlaybackStatus.playing,
        secondsLeft(125),
        onTap: () => opens++,
      );
      Focus.of(tester.element(find.text(barTitle))).requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(opens, 1);
    });
  }
}
