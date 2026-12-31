import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';

import '../pressed_fill_probe.dart';
import '../record_platform_messages.dart';
import '../theme/contrast_ratio.dart';
import '../theme/glass_backdrops.dart';
import 'now_playing_bar_harness.dart';

void main() {
  for (final MapEntry(key: name, value: (status, countdown))
      in barStates.entries) {
    // The imminent time is large text (26 dp bold), so WCAG asks 3:1 of it.
    testWidgets('AC-13: text in the $name state reaches 4.5:1, or 3:1 for '
        'the large imminent time', (tester) async {
      await pumpBar(tester, status, countdown);
      await tester.pumpAndSettle();
      final scheme = barScheme(tester);

      for (final text in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(NowPlayingBar),
          matching: find.byType(Text),
        ),
      )) {
        final color = text.style?.color ?? scheme.onSurface;
        final minimum = color == scheme.error ? 3.0 : 4.5;
        for (final fill in glassBackdropsOf(GlassTint.accent)) {
          expect(
            contrastRatio(color, fill),
            greaterThanOrEqualTo(minimum),
            reason: '"${text.data}"',
          );
        }
      }
    });
  }

  testWidgets('AC-14: pressing shows surfaceHigh and tapping is silent', (
    tester,
  ) async {
    var taps = 0;
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      onTap: () => taps++,
    );
    final calls = recordPlatformCalls(tester);

    final bar = find.byType(NowPlayingBar);
    expect(silentInkIn(tester, bar).enableFeedback, isFalse);
    final press = await tester.startGesture(tester.getCenter(bar));
    await tester.pumpAndSettle();
    expect(
      paintedFillColor(tester, pressedFillIn(bar, first: true)),
      barScheme(tester).surfaceContainerHighest,
    );
    await press.up();
    await tester.pumpAndSettle();

    await tester.tap(bar);
    await tester.pumpAndSettle();

    expect(taps, 2);
    expect(calls, isEmpty, reason: 'no haptic and no system sound');
  });
}
