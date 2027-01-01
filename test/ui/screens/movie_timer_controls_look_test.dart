import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../find_glyph.dart';
import 'compact_timer_harness.dart' show showOn;
import 'movie_timer_harness.dart';
import 'timer_fade_harness.dart' show fakeSystemBars;
import 'timer_ring_harness.dart';

final _movie = movieWithScaresAt('Three Scares', [
  seconds(60),
  seconds(120),
  seconds(400),
], runtime: seconds(600));

final _control = find.byType(PlaybackControl);

/// Each arrow with its glyph.
final _arrows = [
  (skipBack, findGlyph(AppGlyph.skipBack)),
  (skipForward, findGlyph(AppGlyph.skipForward)),
];

Finder _numberIn(Finder arrow) =>
    find.descendant(of: arrow, matching: find.text(skipNumber));

ColorScheme _colors(WidgetTester tester) =>
    Theme.of(tester.element(_control)).colorScheme;

void main() {
  testWidgets('#202 AC-35: the 88 control is centered; a double tap ends '
      'playing', (tester) async {
    final app = await startOnMockupPhone(tester, _movie, elapsed: seconds(5));

    final control = tester.getRect(_control);
    expect(control.size, const Size.square(AppTimerLayout.playbackControl));
    expect(control.center.dx, mockupSize.width / 2);

    await tester.tap(_control);
    await tester.pump();
    await tester.tap(_control);
    await tester.pump();
    expect(app.clock.isRunning, isTrue);
    expect(app.tapFeedback.tapCount, 2);
    expect(find.byTooltip(PlaybackControl.pauseLabel), findsOneWidget);
  });

  for (final textScale in [1.0, 2.0]) {
    testWidgets('#505 AC-24: at 360×640 and ${textScale}x the block is one row '
        'with play/pause centered between two 88 targets', (tester) async {
      useSurface(tester, phone, textScale: textScale);
      await startTimer(tester, _movie, elapsed: seconds(30));

      final control = tester.getRect(_control);
      expect(control.size, const Size.square(AppTimerLayout.playbackControl));
      expect(control.center.dx, phone.width / 2);
      expect(find.byType(SkipButton), findsNWidgets(2));
      final [back, forward] = [
        for (final (arrow, _) in _arrows) tester.getRect(arrow),
      ];
      expect(back.size, const Size.square(88));
      expect(forward.size, const Size.square(88));
      expect(back.center.dy, control.center.dy);
      expect(forward.center.dy, control.center.dy);
      expect(back.center.dx, (AppSpacing.screenEdge + control.left) / 2);
      expect(
        forward.center.dx,
        (control.right + phone.width - AppSpacing.screenEdge) / 2,
      );
      expect(tester.getRect(bottomBlock).height, control.height);
    });

    testWidgets('#505 AC-24: at ${textScale}x each arrow is a 64 glyph in '
        'onSurface with 5 centered on its arc', (tester) async {
      useSurface(tester, phone, textScale: textScale);
      await startTimer(tester, _movie, elapsed: seconds(30));

      for (final (arrow, glyph) in _arrows) {
        final drawn = tester.getRect(glyph);
        expect(drawn.size, const Size.square(64));
        expect(drawn.center, tester.getCenter(arrow));
        expect(
          tester.widget<GlyphIcon>(glyph).color,
          _colors(tester).onSurface,
        );

        final arc = drawn.topLeft + const Offset(32, 34);
        final number = tester.getRect(_numberIn(arrow));
        expect((number.center - arc).distance, lessThan(0.01));
        final text = tester.renderObject<RenderParagraph>(_numberIn(arrow));
        expect(text.text.style!.color, _colors(tester).onSurface);
      }
    });
  }

  test('#505 AC-24: back points counterclockwise and forward is its mirror '
      'image', () {
    final [arc, arrowhead] = AppGlyph.skipBack.path.computeMetrics().toList();
    final top = arc.getTangentForOffset(0)!;
    final tip = arrowhead.getTangentForOffset(arrowhead.length / 2)!.position;
    final tail = arrowhead.getTangentForOffset(0)!.position;
    expect(top.position.dx, closeTo(32, 1e-3));
    expect(tip.dy, closeTo(top.position.dy, 1e-3));
    expect(tip.dx, lessThan(tail.dx), reason: 'it points left at the top');

    final back = AppGlyph.skipBack.path.getBounds();
    final forward = AppGlyph.skipForward.path.getBounds();

    expect(forward.left, closeTo(64 - back.right, 1e-3));
    expect(forward.right, closeTo(64 - back.left, 1e-3));
    expect(forward.top, back.top);
    expect(forward.bottom, back.bottom);
  });

  for (final width in [320.0, 360.0]) {
    for (final textScale in [1.0, 1.3, 2.0, 3.1]) {
      for (final safeHeight in [568.0, 700.0]) {
        testWidgets('#505 AC-25: at $width wide, ${textScale}x and $safeHeight '
            'high the row fits and nothing overlaps', (tester) async {
          await startTimer(tester, _movie, elapsed: seconds(30));
          fakeSystemBars(tester);
          await showOn(
            tester,
            Size(width, safeHeight + 72),
            textScale: textScale,
          );

          expect(tester.takeException(), isNull);
          expectFullyOnScreen(tester, bottomBlock);
          final control = tester.getRect(_control);
          for (final (arrow, glyph) in _arrows) {
            final target = tester.getRect(arrow);
            expect(target.center.dy, control.center.dy);
            expect(target.overlaps(control), isFalse);
            expect(tester.getRect(bottomBlock).intersect(target), target);
            final drawn = tester.getRect(glyph);
            final gap = arrow == skipBack
                ? control.left - drawn.right
                : drawn.left - control.right;
            expect(gap, greaterThanOrEqualTo(AppSpacing.sm));
          }
        });
      }
    }
  }
}
