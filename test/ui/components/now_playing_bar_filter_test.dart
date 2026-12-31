import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../record_platform_messages.dart';
import 'now_playing_bar_harness.dart';

Future<void> _pumpPlaying(
  WidgetTester tester,
  ScareFilter filter, {
  int left = 125,
  double textScale = 1,
}) => pumpBar(
  tester,
  PlaybackStatus.playing,
  secondsLeft(left),
  scareFilter: filter,
  textScale: textScale,
);

void main() {
  testWidgets('AC-19: under Major only the bar shows and says major', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpPlaying(tester, ScareFilter.majorOnly);

    expect(find.text(PlaybackPhaseLabel.nextMajor), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Now playing: $barTitle. Next major scare in, 2 minutes 5 seconds. '
        'Opens the movie.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-19: a filter change is announced once, and later '
      'rebuilds are not', (tester) async {
    final announced = recordAnnouncements(tester);
    await _pumpPlaying(tester, ScareFilter.all);

    await _pumpPlaying(tester, ScareFilter.majorOnly);
    await _pumpPlaying(tester, ScareFilter.majorOnly, left: 124);
    await _pumpPlaying(tester, ScareFilter.majorOnly, left: 123);

    expect(announced, [PlaybackPhaseLabel.nextMajor]);
  });

  testWidgets('AC-19: a filter change with no label change, such as while '
      'paused, is not announced', (tester) async {
    final announced = recordAnnouncements(tester);
    await pumpBar(tester, PlaybackStatus.paused, secondsLeft(125));

    await pumpBar(
      tester,
      PlaybackStatus.paused,
      secondsLeft(125),
      scareFilter: ScareFilter.majorOnly,
    );

    expect(announced, isEmpty);
  });

  testWidgets('AC-20: the longer label does not overflow at 2x text', (
    tester,
  ) async {
    await _pumpPlaying(tester, ScareFilter.majorOnly, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(find.text(PlaybackPhaseLabel.nextMajor), findsOneWidget);
  });
}
