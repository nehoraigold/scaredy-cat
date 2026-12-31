import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/sample_movies.dart';
import '../pull_to_refresh_driver.dart';
import '../refresh_notice_driver.dart';

final _haunting = SampleMovies.haunting.title;

void main() {
  testWidgets('AC-27: a pending notice shows the failure title, then when the '
      'list was saved, over a list that stays usable', (tester) async {
    await RefreshNoticeDriver.launchFailing(tester);

    expect(
      RefreshNoticeDriver.text(tester),
      startsWith(
        '${MovieLoadFailureMessage.of(const MovieNetworkFailure()).title}. '
        'Showing movies last saved on ',
      ),
    );
    expect(find.text(_haunting), findsOneWidget);
    await tester.tap(find.text(_haunting));
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsOneWidget);
  });

  testWidgets('AC-30: the notice stays 8 s', (tester) async {
    await RefreshNoticeDriver.launchFailing(tester);

    await tester.pump(
      AppMotion.noticeDuration - const Duration(milliseconds: 100),
    );
    expect(RefreshNoticeDriver.notice, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await RefreshNoticeDriver.fadeOut(tester);
    expect(RefreshNoticeDriver.notice, findsNothing);
  });

  testWidgets('AC-31: a tap dismisses the notice at once', (tester) async {
    await RefreshNoticeDriver.launchFailing(tester);

    await tester.tap(RefreshNoticeDriver.notice);
    await RefreshNoticeDriver.fadeOut(tester);

    expect(RefreshNoticeDriver.notice, findsNothing);
  });

  testWidgets('AC-31: a swipe up dismisses it; a short drag does not', (
    tester,
  ) async {
    await RefreshNoticeDriver.launchFailing(tester);

    await tester.drag(RefreshNoticeDriver.notice, const Offset(0, -24));
    await RefreshNoticeDriver.fadeOut(tester);
    expect(RefreshNoticeDriver.notice, findsOneWidget);

    await tester.drag(RefreshNoticeDriver.notice, const Offset(0, -60));
    await RefreshNoticeDriver.fadeOut(tester);
    expect(RefreshNoticeDriver.notice, findsNothing);
  });

  testWidgets('AC-32: a second failure restarts the 8 s with the new words', (
    tester,
  ) async {
    await RefreshNoticeDriver.launchFailing(tester);
    await tester.pump(const Duration(seconds: 5));

    RefreshNoticeDriver.report(tester);
    await RefreshNoticeDriver.fadeOut(tester);
    final serverTitle = MovieLoadFailureMessage.of(
      const MovieServerFailure(503),
    ).title;
    expect(RefreshNoticeDriver.text(tester), startsWith(serverTitle));

    await tester.pump(const Duration(seconds: 7));
    expect(RefreshNoticeDriver.notice, findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await RefreshNoticeDriver.fadeOut(tester);
    expect(RefreshNoticeDriver.notice, findsNothing);
  });

  testWidgets('AC-35: a notice from a pull reads like one from an automatic '
      'download', (tester) async {
    final app = await RefreshNoticeDriver.launchFailing(tester);
    final automatic = RefreshNoticeDriver.text(tester);
    await tester.tap(RefreshNoticeDriver.notice);
    await RefreshNoticeDriver.fadeOut(tester);

    app.reader.failNext(const MovieNetworkFailure());
    await PullToRefreshDriver.pullAndRelease(tester);
    await RefreshNoticeDriver.fadeOut(tester);

    expect(RefreshNoticeDriver.text(tester), automatic);
    await PullToRefreshDriver.finishRefresh(tester);
  });
}
