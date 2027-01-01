import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../navigation/screen_slide_harness.dart';
import 'scare_countdown_hero_harness.dart';

const _all = ScareFilter.all;
const _major = ScareFilter.majorOnly;

Future<void> _pumpCounting(WidgetTester tester, ScareFilter filter) => pumpHero(
  tester,
  PlaybackStatus.playing,
  secondsToScare(42),
  scareFilter: filter,
);

void main() {
  testWidgets('AC-19: under Major only the label and the countdown say '
      'major', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpCounting(tester, _major);

    expect(find.text(PlaybackPhaseLabel.nextMajor), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel(PlaybackPhaseLabel.nextMajor)),
      isSemantics(label: PlaybackPhaseLabel.nextMajor, isLiveRegion: true),
    );
    expect(
      find.bySemanticsLabel('42 seconds to the next major scare'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-19: a filter change mid-movie cross-fades the label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpCounting(tester, _all);

    await _pumpCounting(tester, _major);
    await tester.pump(halfFade);

    expect(find.text(PlaybackPhaseLabel.next), findsOneWidget);
    expect(find.text(PlaybackPhaseLabel.nextMajor), findsOneWidget);
    expect(find.semantics.byLabel(PlaybackPhaseLabel.next), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text(PlaybackPhaseLabel.next), findsNothing);
    semantics.dispose();
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-19: with $name the label switches at once', (tester) async {
      useReduceMotionSetting(tester, setting);
      await _pumpCounting(tester, _all);

      await _pumpCounting(tester, _major);
      await tester.pump();

      expect(find.text(PlaybackPhaseLabel.next), findsNothing);
      expect(find.text(PlaybackPhaseLabel.nextMajor), findsOneWidget);
    });
  }

  testWidgets('AC-20: the longer label fits on one line at 2x text', (
    tester,
  ) async {
    await pumpHero(
      tester,
      PlaybackStatus.playing,
      secondsToScare(42),
      scareFilter: _major,
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final label = tester.getRect(find.text(PlaybackPhaseLabel.nextMajor));
    expect(label.width, lessThanOrEqualTo(AppTimerLayout.timerReadout.width));
    expect(tester.widget<Text>(find.byType(Text).first).maxLines, 1);
  });
}
