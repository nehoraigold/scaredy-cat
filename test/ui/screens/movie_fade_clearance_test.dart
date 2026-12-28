import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/movie_details.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../fake_system_insets.dart';
import 'movie_fade_harness.dart';

const _phone = Size(360, 640);

void _expectRowClearOfFade(WidgetTester tester) {
  expect(lastRowRect(tester).bottom, lessThanOrEqualTo(fadeRect(tester).top));
}

void main() {
  testWidgets('#294 AC-1: with no bar, the last row ends above the fade', (
    tester,
  ) async {
    usePhone(tester, _phone);
    fakeSystemInsets(tester, homeIndicator: 34);
    await openLongMovie(tester);
    await scrollToEnd(tester);

    _expectRowClearOfFade(tester);
    expect(fadeRect(tester).height, 34);
    expect(fadeRect(tester).height, lessThan(AppSizes.bottomFadeHeight));
  });

  testWidgets('#294 AC-2: with the bar, the fade is the bar area and the '
      'last row ends screenEdge above it', (tester) async {
    usePhone(tester, _phone);
    await openLongMovie(tester, barShowing: true);
    await scrollToEnd(tester);

    final padding = bodyBottomPadding(tester);
    expect(padding, greaterThan(0));
    expect(fadeRect(tester).height, padding);
    expect(
      fadeRect(tester).top - lastRowRect(tester).bottom,
      moreOrLessEquals(AppSpacing.screenEdge),
    );
  });

  testWidgets('#294 AC-3: at 2x text the relation holds and the fade grows', (
    tester,
  ) async {
    usePhone(tester, _phone);
    await openLongMovie(tester, barShowing: true);
    final heightAt1x = fadeRect(tester).height;

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    await scrollToEnd(tester);

    expect(fadeRect(tester).height, bodyBottomPadding(tester));
    expect(fadeRect(tester).height, greaterThan(heightAt1x));
    _expectRowClearOfFade(tester);
  });

  for (final size in const [Size(320, 568), Size(430, 932)]) {
    testWidgets('#294 AC-4: the last row ends above the fade on $size', (
      tester,
    ) async {
      usePhone(tester, size);
      await openLongMovie(tester, barShowing: true);
      await scrollToEnd(tester);

      _expectRowClearOfFade(tester);
    });
  }

  for (final count in [0, 1]) {
    testWidgets('#294 AC-15: a movie with $count scares builds cleanly', (
      tester,
    ) async {
      usePhone(tester, _phone);
      final movie = movieWithScaresAt('Short Film', [
        for (var i = 1; i <= count; i++) seconds(i * 60),
      ]);
      await openLongMovie(tester, barShowing: true, movie: movie);

      expect(tester.takeException(), isNull);
      expect(find.byType(JumpScareTile), findsNWidgets(count));
      if (count == 1) _expectRowClearOfFade(tester);
    });
  }

  testWidgets('#294 AC-16: the fade stays pinned while scrolling', (
    tester,
  ) async {
    usePhone(tester, _phone);
    await openLongMovie(tester, barShowing: true);
    final before = fadeRect(tester);

    await tester.drag(movieScrollable, const Offset(0, -150));
    await tester.pumpAndSettle();

    expect(fadeRect(tester), before);
    expect(before.bottom, _phone.height);
  });

  testWidgets('#294 AC-18: the movie details still build', (tester) async {
    usePhone(tester, _phone);
    final movie = buildMovie(
      title: 'Detailed Film',
      year: '1963',
      runtime: const Duration(minutes: 112),
      jumpScares: [scareAt(seconds(60))],
    );
    await openLongMovie(tester, movie: movie);

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieDetails), findsOneWidget);
    expect(find.textContaining('1963'), findsOneWidget);
  });
}
