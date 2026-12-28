import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../record_platform_messages.dart';
import 'movie_timer_harness.dart';

final _movie = movieWithScaresAt('The Haunting', [
  const Duration(hours: 1, minutes: 30),
]);

/// About 120 characters.
const _longTitle =
    'The Night the Whole Town of Ravenmoor Heard the Bells '
    'Ring From the Abandoned Church on the Hill Beyond the Old Mill Road';
final _longTitleMovie = movieWithScaresAt(_longTitle, [seconds(60)]);

final _pause = find.byTooltip(PlaybackControl.pauseLabel);
final _play = find.byTooltip(PlaybackControl.playLabel);

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

final _readingOrder = [
  _movie.title,
  'Next warning in',
  'to the next warning',
  'Elapsed',
  'Back 30 seconds',
  'Back 15 seconds',
  'Forward 15 seconds',
  'Forward 30 seconds',
  PlaybackControl.pauseLabel,
];

List<String> _traversal(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    '${node.label} ${node.tooltip}',
];

void main() {
  testWidgets('AC-11: when idle, a long title is shown in full', (
    tester,
  ) async {
    final app = AppHarness([_longTitleMovie]);
    await app.pump(tester);
    await app.openMovie(tester, _longTitle);
    useSurface(tester, phone);
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.text(_longTitle)).maxLines, isNull);
    expect(_paragraph(tester, _longTitle).didExceedMaxLines, isFalse);
  });

  testWidgets('AC-11: on the timer, a long title ellipsizes', (tester) async {
    await startTimerThenResize(
      tester,
      _longTitleMovie,
      phone,
      elapsed: seconds(10),
    );

    final title = tester.widget<Text>(find.text(_longTitle));
    expect(title.maxLines, lessThanOrEqualTo(2));
    expect(title.overflow, TextOverflow.ellipsis);
    expect(_paragraph(tester, _longTitle).didExceedMaxLines, isTrue);
    expectFullyOnScreen(tester, bottomBlock);
  });

  testWidgets('AC-12: screen readers go top block first, then the controls', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    useSurface(tester, phone);
    await startTimer(tester, _movie, elapsed: seconds(42));

    final nodes = _traversal(tester);
    final positions = [
      for (final marker in _readingOrder)
        nodes.indexWhere((node) => node.contains(marker)),
    ];

    expect(positions, isNot(contains(-1)), reason: '$nodes');
    expect(positions, orderedEquals([...positions]..sort()));
    handle.dispose();
  });

  // Since #111 neither control makes a system sound; both confirm through the
  // tap haptic port instead.
  testWidgets('AC-13: adjust announces silently, play/pause gives feedback', (
    tester,
  ) async {
    useSurface(tester, phone);
    final app = await startTimer(tester, _movie, elapsed: seconds(42));
    final announced = recordAnnouncements(tester);
    final platformCalls = recordPlatformCalls(tester);

    await tester.tap(find.text('+15 s'));
    await tester.pump();
    expect(announced, [AdjustTimeRow.movedTo(seconds(57))]);
    expect(platformCalls, isEmpty);
    expect(app.tapFeedback.tapCount, 1);

    await tester.tap(_pause);
    await tester.pump();
    expect(app.tapFeedback.tapCount, 2);
    expect(platformCalls, isEmpty);
    expect(announced, hasLength(1));
  });

  testWidgets('AC-14: rapid taps and a fling keep the controls in place', (
    tester,
  ) async {
    final app = await startTimerThenResize(
      tester,
      _movie,
      shortPhone,
      elapsed: seconds(42),
    );
    final before = tester.getRect(bottomBlock);

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(tap.isEven ? _pause : _play);
      await tester.pump();
      await tester.tap(find.text('+15 s'));
      await tester.pump();
    }
    await tester.fling(topBlock, const Offset(0, -600), 2000);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.getRect(bottomBlock), before);
    expect(app.clock.isRunning, isFalse);
    expect(_play, findsOneWidget);
    expect(find.text('Elapsed 0:01:57'), findsOneWidget);
  });

  testWidgets('AC-15: the controls never move while the timer ticks', (
    tester,
  ) async {
    useSurface(tester, phone);
    final movie = movieWithScaresAt('Soon', [seconds(60)]);
    final app = await startTimer(tester, movie, elapsed: seconds(45));
    final first = tester.getRect(bottomBlock);

    for (var second = 46; second <= 58; second++) {
      app.clock.tickAt(seconds(second));
      await tester.pump();
      expect(tester.getRect(bottomBlock), first, reason: 'at ${second}s');
    }
  });
}
