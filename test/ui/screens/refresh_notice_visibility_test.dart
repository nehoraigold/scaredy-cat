import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/status/top_notice.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../pull_to_refresh_driver.dart';
import '../refresh_notice_driver.dart';
import '../watch_movie.dart';

final _haunting = SampleMovies.haunting.title;

/// A backend build whose launch download succeeded, so nothing shows yet.
Future<AppHarness> _launchFresh(WidgetTester tester) async {
  final app = PullToRefreshDriver.backendApp();
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

/// Fails the next automatic download, two days after the last good one.
Future<void> _failOnReopen(WidgetTester tester, AppHarness app) async {
  app.reader.failNext(const MovieNetworkFailure());
  await app.reopenAfter(tester, const Duration(days: 2));
  await tester.pump();
}

T _read<T>(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<T>();

void main() {
  testWidgets('AC-28, #424 E-12: a failure on another tab shows once, when '
      'Movies is next on screen', (tester) async {
    final app = await _launchFresh(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await _failOnReopen(tester, app);
    expect(RefreshNoticeDriver.anyNotice, findsNothing);

    await tester.tap(find.text('Movies'));
    await tester.pump();
    expect(RefreshNoticeDriver.anyNotice, findsNothing);
    // #424: Movies is on screen from the slide's second frame.
    await tester.pump(const Duration(milliseconds: 16));
    expect(RefreshNoticeDriver.notice, findsOneWidget);
    await tester.pump(AppMotion.move);
    expect(RefreshNoticeDriver.notice, findsOneWidget);

    await tester.tap(RefreshNoticeDriver.notice);
    await RefreshNoticeDriver.fadeOut(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Movies'));
    await tester.pumpAndSettle();
    expect(RefreshNoticeDriver.notice, findsNothing);
  });

  testWidgets('AC-28: a failure under a pushed screen shows once back on '
      'Movies', (tester) async {
    final app = await _launchFresh(tester);
    await app.openMovie(tester, _haunting);

    await _failOnReopen(tester, app);
    expect(RefreshNoticeDriver.notice, findsNothing);

    await app.systemBack(tester);
    expect(RefreshNoticeDriver.notice, findsOneWidget);
  });

  testWidgets('AC-29: a failure mid-movie shows nothing there and leaves '
      'playback alone; Movies shows it afterwards', (tester) async {
    final app = await _launchFresh(tester);
    await app.openMovie(tester, _haunting);
    await watchMovie(tester);
    final playing = _read<MovieSelection>(tester).value;
    final wasPlaying = _read<PlaybackController>(tester).isPlaying;

    await _failOnReopen(tester, app);

    expect(RefreshNoticeDriver.notice, findsNothing);
    expect(_read<MovieSelection>(tester).value, same(playing));
    expect(_read<PlaybackController>(tester).isPlaying, wasPlaying);
    await app.systemBack(tester);
    expect(RefreshNoticeDriver.notice, findsOneWidget);
  });

  testWidgets('AC-33: with a screen reader on it stays until dismissed, as '
      'one live-region button', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await RefreshNoticeDriver.launchFailing(tester);

    await tester.pump(const Duration(seconds: 60));
    final text = RefreshNoticeDriver.text(tester);
    final label = find.bySemanticsLabel(TopNotice.semanticsLabel(text));
    expect(
      tester.getSemantics(label),
      matchesSemantics(
        label: TopNotice.semanticsLabel(text),
        isButton: true,
        isLiveRegion: true,
        hasTapAction: true,
      ),
    );

    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      tester.getSemantics(label).id,
      SemanticsAction.tap,
    );
    await RefreshNoticeDriver.fadeOut(tester);
    expect(RefreshNoticeDriver.notice, findsNothing);
    semantics.dispose();
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-34: under $name it appears and leaves with no fade', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await RefreshNoticeDriver.launchFailing(tester);
      final opacity = tester.widget<Opacity>(
        find
            .ancestor(
              of: RefreshNoticeDriver.notice,
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 1);

      await tester.tap(RefreshNoticeDriver.notice);
      await tester.pump();
      await tester.pump();
      expect(RefreshNoticeDriver.notice, findsNothing);
    });
  }
}
