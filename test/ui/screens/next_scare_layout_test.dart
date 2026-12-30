import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../fake_system_insets.dart';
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

Rect _details(WidgetTester tester) =>
    tester.getRect(find.byType(NextScareDetails));

Future<void> _resize(
  WidgetTester tester,
  Size size, {
  double textScale = 1,
  double pixelRatio = 1,
}) async {
  useSurface(tester, size, textScale: textScale, pixelRatio: pixelRatio);
  await tester.pumpAndSettle();
}

/// The details are in the middle of the space between the ring and the
/// controls.
void _expectDetailsCentered(WidgetTester tester) => expect(
  _details(tester).center.dy,
  moreOrLessEquals(
    (_ring(tester).bottom + tester.getRect(bottomBlock).top) / 2,
  ),
);

void main() {
  for (final (size, textScale) in [
    (mockupSize, 1.0),
    (_midSize, 1.0),
    (phone, 1.0),
    (phone, 2.0),
    (shortPhone, 2.0),
  ]) {
    testWidgets('#108 AC-18, AC-20: at $size and ${textScale}x the ring is '
        'where it is with nothing under it, for every scare and in both '
        'modes', (tester) async {
      final rings = <Rect>{};
      for (final spoilerFree in [false, true]) {
        final app = await startTimerAt(
          tester,
          10,
          movie: _mixedLengths,
          spoilerFree: spoilerFree,
        );
        await _resize(tester, size, textScale: textScale);

        await tapPlaybackControl(tester);
        rings.add(_ring(tester));
        await tapPlaybackControl(tester);
        for (final second in [10, 25, 40, 65, 95]) {
          await tickToSecond(tester, app, second);
          expect(find.byType(NextScareDetails), findsOneWidget);
          rings.add(_ring(tester));
        }
        await tickToSecond(tester, app, 121);
        expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
        rings.add(_ring(tester));

        await app.unmount(tester);
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      }

      expect(rings, hasLength(1));
    });
  }

  for (final spoilerFree in [false, true]) {
    testWidgets('#108 AC-19: ${spoilerFree ? 'on' : 'off'}, whatever shows is '
        'centered between the ring and the controls', (tester) async {
      final app = await startTimerAt(
        tester,
        10,
        spoilerFree: spoilerFree,
        movie: movieOfScares([
          (30, doorSlams, JumpScareType.minor),
          (60, _twoLines, JumpScareType.major),
          (90, somethingMoves, JumpScareType.unknown),
          (120, '', JumpScareType.minor),
        ]),
      );
      await _resize(tester, mockupSize);

      for (final second in [10, 40, 65, 95]) {
        await tickToSecond(tester, app, second);
        _expectDetailsCentered(tester);
        expectNothingScrolls(tester);
      }
    });
  }

  testWidgets('#108 AC-19: at 2x text on a tall screen a 2-line description '
      'fits, centered', (tester) async {
    await startTimerAt(tester, 10, movie: threeScares(first: _twoLines));
    await _resize(tester, const Size(390, 1400), textScale: 2);

    _expectDetailsCentered(tester);
    expectNothingScrolls(tester);
  });

  for (final (physicalHeight, pixelRatio) in [(2286, 2.5), (2740, 3.0)]) {
    testWidgets('#108: on a tall screen $physicalHeight px high at '
        '${pixelRatio}x, a fractional height leaves nothing to scroll', (
      tester,
    ) async {
      await startTimerAt(tester, 10, spoilerFree: true);
      await _resize(
        tester,
        Size(390, physicalHeight / pixelRatio),
        pixelRatio: pixelRatio,
      );

      _expectDetailsCentered(tester);
      expectNothingScrolls(tester);
    });
  }

  testWidgets('#108: with iPhone insets a 1-line description fits and a '
      '2-line one shows without scrolling', (tester) async {
    fakeSystemInsets(tester, top: 47, homeIndicator: 34);
    final app = await startTimerAt(tester, 10, movie: _mixedLengths);
    await _resize(tester, mockupSize);
    expectNothingScrolls(tester);

    await tickToSecond(tester, app, 40);

    final details = _details(tester);
    expect(details.top, greaterThan(_ring(tester).bottom));
    expect(details.bottom, lessThan(tester.getRect(bottomBlock).top));
  });

  for (final spoilerFree in [false, true]) {
    testWidgets('#108 AC-21: ${spoilerFree ? 'on' : 'off'} at 360×640 with no '
        'system bars and a 1-line title, the ring, the type and the controls '
        'show without scrolling', (tester) async {
      await startTimerAt(tester, 10, spoilerFree: spoilerFree);
      await _resize(tester, phone);

      expectRingAndControlsShow(tester);
      final icon = tester.getRect(detailsIcon);
      expect(tester.getRect(topBlock).intersect(icon), icon);
    });
  }

  for (final size in [shortPhone, landscapePhone]) {
    testWidgets('#108 AC-22: off at $size and 2x text, the ring and a 6-line '
        'description scroll together to the last line', (tester) async {
      await startTimerAt(tester, 10, movie: threeScares(first: sixLines));
      await _resize(tester, size, textScale: 2);
      final header = tester.getRect(find.byType(ScreenHeader));
      final controls = tester.getRect(bottomBlock);
      final ring = _ring(tester);
      expect(ring.size, const Size.square(AppSizes.timerRingMin));
      expect(_details(tester).top - ring.bottom, AppSpacing.xs);

      final position = topBlockPosition(tester)
        ..jumpTo(topBlockPosition(tester).maxScrollExtent);
      await tester.pumpAndSettle();

      expect(position.pixels, greaterThan(0));
      expect(_ring(tester), ring.translate(0, -position.pixels));
      final description = find.text(sixLines);
      final area = tester.getRect(topBlock);
      expect(
        tester.getRect(description).bottom,
        moreOrLessEquals(area.bottom - AppSpacing.xs),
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
