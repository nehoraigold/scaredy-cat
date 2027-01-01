import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../fake_system_insets.dart';
import 'movie_timer_harness.dart';
import 'timer_ring_harness.dart';

final _conjuring = movieWithScaresAt(
  'The Conjuring',
  [const Duration(minutes: 37, seconds: 6)],
  runtime: const Duration(hours: 1, minutes: 52),
  description: 'Door slams',
);

double _fontSize(WidgetTester tester, String text) =>
    drawnStyle(tester, text).fontSize!;

// AC-22 and the 1:23:45 width are in test/ui/golden/timer_readout_fit_test,
// for the real fonts.
void main() {
  for (final (left, shown, size) in [
    (const Duration(minutes: 59, seconds: 59), '59:59', 100.0),
    (const Duration(hours: 1), '1:00:00', 80.0),
  ]) {
    testWidgets('AC-23: $shown is drawn at $size', (tester) async {
      await startOnMockupPhone(tester, movieWithScaresAt('Edge', [left]));

      expect(_fontSize(tester, shown), size);
    });
  }

  testWidgets('AC-25: on 320×480 at 2x the ring stays 240 and scrolls', (
    tester,
  ) async {
    await startTimerThenResize(
      tester,
      _conjuring,
      const Size(320, 480),
      elapsed: seconds(30),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(TimerRing)),
      const Size.square(AppTimerLayout.timerRingMin),
    );
    await tester.drag(topBlock, const Offset(0, -1000));
    await tester.pumpAndSettle();
    final position = topBlockPosition(tester);
    expect(position.pixels, position.maxScrollExtent);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-26: resizing while it runs resizes the ring, keeps state', (
    tester,
  ) async {
    final app = await startOnMockupPhone(tester, _conjuring);
    app.clock.tickAt(seconds(30));
    await tester.pump();
    expect(
      tester.getSize(find.byType(TimerRing)).width,
      AppTimerLayout.timerRing,
    );

    useSurface(tester, phone, textScale: 1);
    await tester.pumpAndSettle();
    app.clock.tickAt(seconds(31));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(TimerRing)).width, lessThan(350));
    expect(find.text('Elapsed 0:00:31'), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-28: header and controls are pinned, 20 in from the sides, '
      '60 from the top and 44 from the bottom with iPhone insets', (
    tester,
  ) async {
    fakeSystemInsets(tester, top: 47, homeIndicator: 34);
    await startOnMockupPhone(tester, _conjuring, elapsed: seconds(30));

    final header = tester.getRect(find.byType(ScreenHeader));
    expect(header.top, 47 + AppSpacing.headerTop);
    expect(header.left, AppSpacing.screenEdge);
    expect(header.right, mockupSize.width - AppSpacing.screenEdge);
    final control = tester.getRect(find.byType(PlaybackControl));
    expect(mockupSize.height - control.bottom, 44);
    expectNothingScrolls(tester);
  });

  testWidgets('AC-30: the background is the radial timer gradient, and no '
      'progress bar is left', (tester) async {
    await startOnMockupPhone(tester, _conjuring, elapsed: seconds(30));

    final background = tester.widget<ScreenBackground>(
      find.byType(ScreenBackground),
    );
    expect(background.gradient, AppLook.standard.gradients.timerBackground);
    expect(background.gradient, isA<RadialGradient>());
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('AC-41: elapsed 10:00:00 and 100:00:00 stay on one line', (
    tester,
  ) async {
    final app = await startOnMockupPhone(
      tester,
      movieWithScaresAt('Endless', [seconds(0)]),
    );
    for (final (at, shown) in [
      (const Duration(hours: 10), 'Elapsed 10:00:00'),
      (const Duration(hours: 100), 'Elapsed 100:00:00'),
    ]) {
      app.clock.tickAt(at);
      await tester.pump();

      final line = tester.renderObject<RenderParagraph>(find.text(shown));
      expect(line.size.height, lessThan(2 * line.text.style!.fontSize!));
      expect(tester.takeException(), isNull);
    }
  });
}
