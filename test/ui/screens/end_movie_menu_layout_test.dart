import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/motion/end_fade_mask.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';
import 'end_movie_harness.dart';

final _longTitle = movieWithScaresAt(
  'The Night the Whole Town of Ravenmoor Heard the Bells',
  [seconds(65)],
  runtime: seconds(90),
);

final _mask = find.byType(EndFadeMask);

List<Rect> _layout(WidgetTester tester) => [
  tester.getRect(_mask),
  tester.getRect(find.byType(TimerRing)),
  tester.getRect(skipBack),
  tester.getRect(skipForward),
  tester.getRect(find.byType(PlaybackControl)),
];

Future<void> _useReduceMotion(WidgetTester tester, {required bool on}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: on);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  for (final movie in <Movie>[endMovie, _longTitle]) {
    testWidgets('AC-9: the menu never moves the title, ring or controls '
        '(${movie.title})', (tester) async {
      await startWatching(tester, movie);
      final before = _layout(tester);

      await tester.tap(endMenu);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(_layout(tester), before);
      await tester.pumpAndSettle();
      expect(_layout(tester), before);

      await tester.tapAt(tester.getCenter(find.byType(TimerRing)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(_layout(tester), before);
      await tester.pumpAndSettle();
      expect(_layout(tester), before);
    });
  }

  testWidgets('AC-11: at 200% text End movie scales down to fit', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await startWatching(tester, endMovie);

    await openEndMenu(tester);

    expect(tester.takeException(), isNull);
    final capsule = tester.getRect(endMenu);
    expect(capsule.width, AppTimerLayout.endMovieMenuWidth);
    final label = tester.getRect(
      find.descendant(
        of: endMenu,
        matching: find.text(EndMovieMenuButton.endLabel),
      ),
    );
    expect(capsule.contains(label.topLeft), isTrue);
    expect(capsule.contains(label.bottomRight), isTrue);
  });

  testWidgets('AC-12: with reduce motion one pump opens and closes the menu', (
    tester,
  ) async {
    await _useReduceMotion(tester, on: true);
    await startWatching(tester, endMovie);
    final mask = tester.widget<EndFadeMask>(_mask);

    await tester.tap(endMenu);
    await tester.pump();
    expect(tester.getSize(endMenu).width, AppTimerLayout.endMovieMenuWidth);
    expect(mask.progress.value, 1);
    expect(find.text(EndMovieMenuButton.endLabel), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(TimerRing)));
    await tester.pump();
    expect(tester.getSize(endMenu).width, AppSizes.backButton);
    expect(mask.progress.value, 0);
  });

  testWidgets('AC-12: without reduce motion the width animates', (
    tester,
  ) async {
    await _useReduceMotion(tester, on: false);
    await startWatching(tester, endMovie);

    await tester.tap(endMenu);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));

    final width = tester.getSize(endMenu).width;
    expect(width, greaterThan(AppSizes.backButton));
    expect(width, lessThan(AppTimerLayout.endMovieMenuWidth));
  });

  testWidgets('E-11: the open capsule covers the last 62 dp of a long title, '
      'which fades over the 28 dp before', (tester) async {
    await startWatching(tester, _longTitle);
    await openEndMenu(tester);

    final mask = tester.widget<EndFadeMask>(_mask);
    const inset =
        AppTimerLayout.endMovieMenuWidth -
        AppSizes.backButton -
        AppSpacing.headerGap;
    expect(mask.inset, inset);
    expect(inset, 62);
    expect(mask.fadeWidth, AppTimerLayout.menuTitleFade);
    final title = tester.getRect(_mask);
    expect(title.right - tester.getRect(endMenu).left, inset);
    final stops = mask.gradientAt(width: title.width, progress: 1).stops!;
    expect(stops[0] * title.width, closeTo(title.width - 90, 1e-9));
    expect(stops[1] * title.width, closeTo(title.width - 62, 1e-9));
  });
}
