import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/adjust_time_button.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_at.dart';
import '../components/adjust_time_row_finders.dart';
import 'timer_ring_harness.dart';

/// Plus stays enabled up to the last scare, at 6:40.
final _movie = movieWithScaresAt('Three Scares', [
  seconds(60),
  seconds(120),
  seconds(400),
], runtime: seconds(600));

ColorScheme _colors(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(AdjustTimeRow))).colorScheme;

void main() {
  testWidgets('AC-31: four equal plain-glass capsules, 56 high, 8 apart, '
      'labels 17/w600 white with U+2212', (tester) async {
    await startOnMockupPhone(tester, _movie, elapsed: seconds(30));

    final rects = [
      for (final label in adjustLabels) tester.getRect(adjustButton(label)),
    ];
    for (final rect in rects) {
      expect(rect.size, Size(rects.first.width, 56));
    }
    for (var i = 1; i < rects.length; i++) {
      expect(rects[i].left - rects[i - 1].right, AppSpacing.sm);
    }
    for (final glass in tester.widgetList<GlassSurface>(
      find.descendant(
        of: find.byType(AdjustTimeRow),
        matching: find.byType(GlassSurface),
      ),
    )) {
      expect(glass.tint, GlassTint.plain);
      expect(glass.borderRadius, BorderRadius.circular(AppRadius.capsule));
    }
    final label = drawnStyle(tester, adjustLabels[0]);
    expect((label.fontSize, label.fontWeight), (17, FontWeight.w600));
    expect(label.color, _colors(tester).onSurface);
    expect(adjustLabels[0], startsWith('−'));
  });

  testWidgets('AC-31: at 2x text the buttons grow and labels scale down', (
    tester,
  ) async {
    await startOnMockupPhone(
      tester,
      _movie,
      elapsed: seconds(30),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final height = tester.getSize(adjustButton(adjustLabels[0])).height;
    expect(height, greaterThanOrEqualTo(AppSizes.adjustTimeButtonHeight));
    for (final label in adjustLabels) {
      final text = tester.getRect(find.text(label));
      final button = tester.getRect(adjustButton(label));
      expect(button.intersect(text), text, reason: label);
    }
  });

  testWidgets('AC-33: a disabled button is muted and its tap does nothing', (
    tester,
  ) async {
    final app = await startOnMockupPhone(tester, _movie);

    expect(
      drawnStyle(tester, adjustLabels[0]).color,
      _colors(tester).onSurfaceVariant,
    );
    expect(isAdjustEnabled(tester, adjustLabels[0]), isFalse);
    await tester.tap(find.text(adjustLabels[0]));
    await tester.pump();
    expect(app.tapFeedback.tapCount, 0);
    expect(app.clock.elapsed, Duration.zero);
  });

  testWidgets('AC-34: ten quick +15 s taps apply ten times, and the ring '
      'and elapsed agree', (tester) async {
    final app = await startOnMockupPhone(tester, _movie, elapsed: seconds(5));

    for (var tap = 0; tap < 10; tap++) {
      await tester.tap(find.text('+15 s'));
      await tester.pump();
    }

    expect(app.tapFeedback.tapCount, 10);
    expect(app.clock.elapsed, seconds(155));
    expect(find.text('Elapsed 0:02:35'), findsOneWidget);
    expect(ringPainter(tester).progress, timerPlayback(tester).progress);
  });

  testWidgets('AC-35: the 88 control sits 24 below the row; a double tap '
      'ends playing', (tester) async {
    final app = await startOnMockupPhone(tester, _movie, elapsed: seconds(5));

    final control = tester.getRect(find.byType(PlaybackControl));
    expect(control.size, const Size.square(AppSizes.playbackControl));
    final row = tester.getRect(find.byType(AdjustTimeRow));
    expect(control.top - row.bottom, AppSpacing.lg);
    expect(control.center.dx, mockupSize.width / 2);

    await tester.tap(find.byType(PlaybackControl));
    await tester.pump();
    await tester.tap(find.byType(PlaybackControl));
    await tester.pump();
    expect(app.clock.isRunning, isTrue);
    expect(app.tapFeedback.tapCount, 2);
    expect(find.byTooltip(PlaybackControl.pauseLabel), findsOneWidget);
  });

  testWidgets('AC-32: the button reads its full label, not "−30 s"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await startOnMockupPhone(tester, _movie, elapsed: seconds(30));

    expect(find.bySemanticsLabel('Back 30 seconds'), findsOneWidget);
    expect(find.bySemanticsLabel(adjustLabels[0]), findsNothing);
    expect(
      tester.widget<AdjustTimeButton>(adjustButton(adjustLabels[0])).label,
      adjustLabels[0],
    );
    semantics.dispose();
  });
}
