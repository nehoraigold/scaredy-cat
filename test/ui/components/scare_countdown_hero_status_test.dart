import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import 'component_harness.dart';

final _left42 = ScareCountdown.until(seconds(42), elapsed: Duration.zero);
final _checkIcon = find.byIcon(Icons.check_circle_outline_rounded);

Future<void> _pumpHero(
  WidgetTester tester,
  PlaybackStatus status,
  ScareCountdown? countdown,
) => pumpComponent(
  tester,
  ScareCountdownHero(
    phase: PlaybackPhase.of(status, countdown),
    countdown: countdown,
  ),
);

void main() {
  testWidgets('AC-4: paused holds the number, or shows none if no scare', (
    tester,
  ) async {
    await _pumpHero(tester, PlaybackStatus.paused, _left42);
    expect(find.text('PAUSED'), findsOneWidget);
    expect(find.text('00:42'), findsOneWidget);

    await _pumpHero(tester, PlaybackStatus.paused, null);
    expect(find.text('PAUSED'), findsOneWidget);
    expect(find.text('00:42'), findsNothing);
  });

  testWidgets('AC-5, #199 AC-11: finished shows the label and a check only', (
    tester,
  ) async {
    await _pumpHero(tester, PlaybackStatus.finished, _left42);

    expect(find.text('THE MOVIE IS OVER'), findsOneWidget);
    expect(find.text('00:42'), findsNothing);
    final icon = tester.widget<Icon>(_checkIcon);
    final scheme = appTheme(tester, _checkIcon).colorScheme;
    expect(icon.color, scheme.secondary);
  });

  testWidgets('AC-8: the labels are live regions; the check is hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final (status, label) in [
      (PlaybackStatus.paused, PlaybackPhaseLabel.paused),
      (PlaybackStatus.finished, PlaybackPhaseLabel.finished),
    ]) {
      await _pumpHero(tester, status, null);
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(isLiveRegion: true),
      );
    }
    expect(
      find.ancestor(of: _checkIcon, matching: find.byType(ExcludeSemantics)),
      findsWidgets,
    );
    semantics.dispose();
  });
}
