import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../refresh_notice_driver.dart';
import 'reader_app_harness.dart';
import 'tab_edge_pull_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';
import 'tab_swipe_stub_harness.dart';

/// Drags 200 dp sideways by [dx]'s sign and lets go: each of [parts] gives
/// with the finger and returns, on the same tab. Timed pumps, because the
/// loading dots never settle.
Future<void> _expectPulls(
  WidgetTester tester,
  List<Finder> parts, {
  required double dx,
}) async {
  List<double> lefts() => [
    for (final part in parts) tester.getTopLeft(part).dx,
  ];
  final atRest = lefts();
  final tab = selectedTab(tester);

  final finger = await tester.startGesture(tester.getCenter(swipePages));
  await dragDp(tester, finger, dx);
  expect(lefts(), [
    for (final left in atRest) isOffset(left + dx.sign * pullFor(dx.abs())),
  ]);
  await finger.up();
  await tester.pump();
  await tester.pump(AppMotion.move);

  expect(lefts(), atRest);
  expect(selectedTab(tester), tab);
}

void main() {
  final states = <String, (MovieReader Function(), Finder)>{
    'loading': (PendingMovieReader.new, find.byType(MovieListLoadingView)),
    'empty': (
      () => FakeMovieReader.returning(const []),
      find.text(MoviesScreen.emptyTitle),
    ),
    'failed': (
      () => FakeMovieReader.failing(const MovieNetworkFailure()),
      find.byType(MovieLoadErrorView),
    ),
  };
  states.forEach((name, state) {
    testWidgets('AC-19: the $name view pulls and returns', (tester) async {
      final (createReader, view) = state;
      await pumpAppReading(tester, createReader());
      await tester.pump(ms(500));

      await _expectPulls(tester, [view], dx: 200);
    });
  });

  testWidgets('AC-19: the failed-refresh notice pulls with the list', (
    tester,
  ) async {
    await RefreshNoticeDriver.launchFailing(tester);
    await tester.pump(ms(500));

    await _expectPulls(tester, [
      RefreshNoticeDriver.notice,
      find.byType(MovieRow),
    ], dx: 200);
  });

  testWidgets('AC-20: in right-to-left text the content follows the finger '
      'past each end', (tester) async {
    await TabSwipeStubHarness().pump(tester, direction: TextDirection.rtl);

    await _expectPulls(tester, [find.text(moviesButton)], dx: -200);
    await slowSwipe(tester, 0.6);
    expect(selectedTab(tester), 1);
    await _expectPulls(tester, [stubSwitch], dx: 200);
  });
}
