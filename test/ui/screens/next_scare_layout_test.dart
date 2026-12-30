import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../timer_harness.dart' show tapPlaybackControl;
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_ring_harness.dart' show mockupSize;

const _twoLines = 'Door slams\nupstairs';

/// Every kind of scare and length of description, 30 s apart.
final _mixedLengths = movieOfScares([
  (30, doorSlams, JumpScareType.minor),
  (60, _twoLines, JumpScareType.major),
  (90, sixLines, JumpScareType.unknown),
  (120, '', JumpScareType.minor),
]);

/// Between the sizes that pin the ring at its largest and its smallest.
const _midSize = Size(390, 680);

Rect _ring(WidgetTester tester) => tester.getRect(find.byType(TimerRing));

Future<void> _resize(
  WidgetTester tester,
  Size size, {
  double textScale = 1,
}) async {
  useSurface(tester, size, textScale: textScale);
  await tester.pumpAndSettle();
}

void main() {
  for (final (size, textScale) in [
    (mockupSize, 1.0),
    (_midSize, 1.0),
    (phone, 1.0),
    (phone, 2.0),
    (shortPhone, 2.0),
  ]) {
    for (final spoilerFree in [false, true]) {
      testWidgets('#108 AC-18: ${spoilerFree ? 'on' : 'off'}, at $size and '
          '${textScale}x the ring never moves', (tester) async {
        final app = await startTimerAt(
          tester,
          10,
          movie: _mixedLengths,
          spoilerFree: spoilerFree,
        );
        await _resize(tester, size, textScale: textScale);
        final ring = _ring(tester);

        await tapPlaybackControl(tester);
        expect(_ring(tester), ring, reason: 'paused');
        await tapPlaybackControl(tester);
        for (final second in [25, 40, 65, 95]) {
          await tickToSecond(tester, app, second);
          expect(_ring(tester), ring, reason: 'at $second s');
        }
        await tickToSecond(tester, app, 121);
        expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
        expect(_ring(tester), ring, reason: 'no more warnings');
      });
    }
  }

  for (final size in [const Size(390, 1400), mockupSize]) {
    testWidgets('#108 AC-19: at 2x text and $size a 2-line description fits '
        'its room, centered with the ring', (tester) async {
      await startTimerAt(tester, 10, movie: threeScares(first: _twoLines));
      await _resize(tester, size, textScale: 2);

      expectNothingScrolls(tester);
      final area = tester.getRect(topBlock);
      final roomEnd =
          _ring(tester).bottom +
          NextScareDetails.reservedHeight(
            ScareVisibility.everything.timer,
            const TextScaler.linear(2),
          );
      expect(tester.getRect(find.text(_twoLines)).bottom, roomEnd);
      expect(
        _ring(tester).top - area.top,
        moreOrLessEquals(area.bottom - roomEnd),
      );
    });
  }

  testWidgets('#108 AC-20: off, the ring is smaller by exactly the '
      'description\'s room', (tester) async {
    final widths = <double>[];
    for (final spoilerFree in [false, true]) {
      final app = await startTimerAt(tester, 10, spoilerFree: spoilerFree);
      await _resize(tester, _midSize);
      widths.add(_ring(tester).width);
      await app.unmount(tester);
      tester.view.reset();
    }

    final [off, on] = widths;
    expect(off, greaterThan(AppSizes.timerRingMin));
    expect(on, lessThan(AppSizes.timerRing));
    // Two 22.4 dp lines, each painted 22 high.
    expect(on - off, moreOrLessEquals(AppSpacing.sm + 2 * 22));
  });

  testWidgets('#108 AC-21: off at 360×640, the ring and the controls show '
      'without scrolling', (tester) async {
    await startTimerAt(tester, 10);
    await _resize(tester, phone);

    expectRingAndControlsShow(tester);
  });

  for (final size in [shortPhone, landscapePhone]) {
    testWidgets('#108 AC-22: off at $size and 2x text, the ring and a 6-line '
        'description scroll together to the last line', (tester) async {
      await startTimerAt(tester, 10, movie: threeScares(first: sixLines));
      await _resize(tester, size, textScale: 2);
      final header = tester.getRect(find.byType(ScreenHeader));
      final controls = tester.getRect(bottomBlock);
      final ring = _ring(tester);
      expect(ring.size, const Size.square(AppSizes.timerRingMin));

      final position = topBlockPosition(tester)
        ..jumpTo(topBlockPosition(tester).maxScrollExtent);
      await tester.pumpAndSettle();

      expect(position.pixels, greaterThan(0));
      expect(_ring(tester), ring.translate(0, -position.pixels));
      final description = find.text(sixLines);
      final area = tester.getRect(topBlock);
      expect(
        tester.getRect(description).bottom,
        moreOrLessEquals(area.bottom - AppSpacing.md),
      );
      final paragraph = tester.renderObject<RenderParagraph>(description);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(tester.getRect(find.byType(ScreenHeader)), header);
      expect(tester.getRect(bottomBlock), controls);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('#108 AC-23: scrolled to the end, a shorter or blank next '
      'description keeps the scroll in range', (tester) async {
    final app = await startTimerAt(
      tester,
      10,
      movie: movieOfScares([
        (30, sixLines, JumpScareType.minor),
        (60, doorSlams, JumpScareType.major),
        (90, '', JumpScareType.minor),
      ]),
    );
    await _resize(tester, shortPhone, textScale: 2);
    final position = topBlockPosition(tester)
      ..jumpTo(topBlockPosition(tester).maxScrollExtent);
    await tester.pumpAndSettle();

    for (final second in [40, 65]) {
      final before = position.maxScrollExtent;
      await tickToSecond(tester, app, second);

      expect(position.maxScrollExtent, lessThan(before));
      expect(position.pixels, inInclusiveRange(0, position.maxScrollExtent));
      expect(tester.takeException(), isNull);
    }
  });
}
