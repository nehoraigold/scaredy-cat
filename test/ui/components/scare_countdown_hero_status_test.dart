import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../find_glyph.dart';
import 'component_harness.dart';
import 'scare_countdown_hero_harness.dart';

final _left42 = secondsToScare(42);
final _checkIcon = findGlyph(AppGlyph.checkCircle);

void main() {
  testWidgets('AC-4: paused holds the number, or shows none if no scare', (
    tester,
  ) async {
    await pumpHero(tester, PlaybackStatus.paused, _left42);
    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expect(find.text('00:42'), findsOneWidget);

    await pumpHero(tester, PlaybackStatus.paused, null);
    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expect(find.text('00:42'), findsNothing);
  });

  testWidgets('AC-5, #202 AC-18: finished shows the label, the check glyph '
      'at 48 and the elapsed time', (tester) async {
    await pumpHero(
      tester,
      PlaybackStatus.finished,
      _left42,
      elapsed: const Duration(minutes: 90),
    );

    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    expect(find.text('00:42'), findsNothing);
    expect(find.text('Elapsed 1:30:00'), findsOneWidget);
    final icon = tester.widget<GlyphIcon>(_checkIcon);
    final scheme = appTheme(tester, _checkIcon).colorScheme;
    expect(icon.color, scheme.secondary);
    expect(icon.size, const Size.square(AppTimerLayout.statusIcon));
  });

  testWidgets('AC-8: the labels are live regions; the check is hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final (status, label) in [
      (PlaybackStatus.paused, PlaybackPhaseLabel.paused),
      (PlaybackStatus.finished, PlaybackPhaseLabel.finished),
    ]) {
      await pumpHero(tester, status, null);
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
