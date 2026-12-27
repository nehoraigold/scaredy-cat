import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/ui/components/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

double? _shownValue(WidgetTester tester) => tester
    .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
    .value;

void main() {
  const cases = [(0.0, 0.0), (0.5, 0.5), (1.0, 1.0), (-0.2, 0.0), (1.4, 1.0)];
  for (final (given, shown) in cases) {
    testWidgets('AC-26: progress $given shows as $shown', (tester) async {
      await pumpComponent(tester, NowPlayingProgressRing(progress: given));

      expect(_shownValue(tester), shown);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('AC-26: the ring is small and never announced', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const NowPlayingProgressRing(progress: 0.5));

    expect(
      tester.getSize(find.byType(NowPlayingProgressRing)),
      const Size.square(AppSizes.nowPlayingRing),
    );
    expect(
      find.descendant(
        of: find.byType(NowPlayingProgressRing),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-24: the ring is on the left, before the title, and the '
      'chevron is gone', (tester) async {
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      progress: 0.3,
    );

    final ring = tester.getRect(find.byType(NowPlayingProgressRing));
    expect(ring.right, lessThan(tester.getTopLeft(find.text(barTitle)).dx));
    expect(_shownValue(tester), 0.3);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });
}
