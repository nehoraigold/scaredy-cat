import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../app_harness.dart';
import 'bottom_fade_harness.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_fade_harness.dart';

const _narrowPhone = Size(320, 400);

Movie _described(String description, {String title = 'Boo'}) =>
    movieOfScares([(30, description, JumpScareType.minor)], title: title);

/// Starts [movie]'s timer and shows it on [size] at [textScale].
Future<AppHarness> _show(
  WidgetTester tester,
  Movie movie, {
  Size size = phone,
  double textScale = 1,
  bool bars = false,
  bool spoilerFree = false,
  int second = 10,
}) async {
  final app = await startTimerAt(
    tester,
    second,
    movie: movie,
    spoilerFree: spoilerFree,
  );
  if (bars) fakeSystemBars(tester);
  useSurface(tester, size, textScale: textScale);
  await tester.pumpAndSettle();
  return app;
}

void _expectSmallestRing(WidgetTester tester) => expect(
  tester.getSize(find.byType(TimerRing)),
  const Size.square(AppTimerLayout.timerRingMin),
);

// AC-1, AC-2, AC-6 and AC-12 are in
// test/ui/golden/short_timer_fit_real_fonts_test, for the real fonts.
void main() {
  testWidgets('#460 AC-3: at 0:00 with both bars a 2-line description shows '
      'in full without scrolling', (tester) async {
    await _show(tester, _described(twoLines), bars: true, second: 0);

    expect(find.text('Elapsed 0:00:00'), findsOneWidget);
    expect(find.text(twoLines), findsOneWidget);
    expectDialFits(tester);
  });

  for (final textScale in [1.0, 1.3, 2.0]) {
    for (final title in ['Boo', 'Boo\nHoo']) {
      for (final spoilerFree in [false, true]) {
        for (final bars in [false, true]) {
          testWidgets('#460 AC-4: at ${textScale}x with a '
              '${title.split('\n').length}-line title, spoiler-free '
              '${spoilerFree ? 'on' : 'off'} and ${bars ? 'both' : 'no'} '
              'bars, nothing looks cut off by accident', (tester) async {
            await _show(
              tester,
              _described(twoLines, title: title),
              textScale: textScale,
              bars: bars,
              spoilerFree: spoilerFree,
            );

            expectCutOffCleanly(tester);
          });
        }
      }
    }
  }

  testWidgets('#460 AC-5: at 2x a 6-line description fades until it is '
      'scrolled to its last line, and again once scrolled back', (
    tester,
  ) async {
    await _show(tester, _described(sixLines), textScale: 2);
    final header = tester.getRect(find.byType(ScreenHeader));
    final controls = tester.getRect(bottomBlock);
    void expectPinned() {
      expect(tester.getRect(find.byType(ScreenHeader)), header);
      expect(tester.getRect(bottomBlock), controls);
    }

    expectDialFades(tester);

    await scrollDial(tester, toEnd: true);
    expect(dialFade, findsNothing);
    final text = tester.getRect(find.text(sixLines));
    expect(text.bottom, lessThanOrEqualTo(tester.getRect(dialArea).bottom));
    final paragraph = tester.renderObject<RenderParagraph>(find.text(sixLines));
    expect(paragraph.didExceedMaxLines, isFalse);
    expectPinned();

    await scrollDial(tester, toEnd: false);
    expectDialFades(tester);
    expectPinned();
  });

  for (final (size, spoilerFree) in [
    (landscapePhone, false),
    (landscapePhone, true),
    (_narrowPhone, false),
  ]) {
    testWidgets('#460 AC-7: on $size at 2x, spoiler-free '
        '${spoilerFree ? 'on' : 'off'}, the ring keeps its minimum and '
        'fades until scrolled to the end', (tester) async {
      await _show(
        tester,
        _described(twoLines),
        size: size,
        textScale: 2,
        spoilerFree: spoilerFree,
      );

      _expectSmallestRing(tester);
      expectDialFades(tester);

      await scrollDial(tester, toEnd: true);
      expect(dialFade, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('#460 AC-7: on $_narrowPhone at 2x, spoiler-free on, the ring '
      'keeps its minimum and everything fits', (tester) async {
    await _show(
      tester,
      _described(twoLines),
      size: _narrowPhone,
      textScale: 2,
      spoilerFree: true,
    );

    _expectSmallestRing(tester);
    expectDialFits(tester);
  });

  testWidgets('#460 AC-8: the fade follows the next scare\'s description '
      'without any scrolling', (tester) async {
    final app = await _show(
      tester,
      movieOfScares([
        (30, sixLines, JumpScareType.minor),
        (60, '', JumpScareType.major),
        (90, sixLines, JumpScareType.minor),
      ]),
      textScale: 2,
    );
    expectDialFades(tester);

    await tickToSecond(tester, app, 40);
    expectDialFits(tester);
    expect(topBlockPosition(tester).pixels, 0);

    await tickToSecond(tester, app, 65);
    expectDialFades(tester);
    expect(topBlockPosition(tester).pixels, 0);
  });

  testWidgets('#460 AC-9: a drag that starts on the fade scrolls, and the '
      'fade adds no semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _described(sixLines), textScale: 2);
    expectDialFades(tester);
    final drawn = find.descendant(
      of: dialFade,
      matching: find.bySubtype<RenderObjectWidget>(),
    );
    expect(drawn, findsWidgets);
    for (final render in tester.renderObjectList(drawn)) {
      expect(render.debugSemantics, isNull);
    }

    await tester.dragFrom(
      fadeRectIn(tester, dialArea).center,
      const Offset(0, -100),
    );
    await tester.pumpAndSettle();

    expect(topBlockPosition(tester).pixels, greaterThan(0));
    semantics.dispose();
  });
}
