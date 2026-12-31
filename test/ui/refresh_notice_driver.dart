import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notices.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/status/top_notice.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'app_harness.dart';
import 'pull_to_refresh_driver.dart';

/// Launches apps whose refresh fails and reads the notice they show.
abstract final class RefreshNoticeDriver {
  static Finder get notice => find.byType(TopNotice);

  /// Also finds a notice on a hidden tab or under a pushed screen.
  static Finder get anyNotice => find.byType(TopNotice, skipOffstage: false);

  static String text(WidgetTester tester) =>
      tester.widget<TopNotice>(notice).text;

  /// A backend build whose saved list is [savedAge] old and whose launch
  /// download fails, pumped until the notice (if any) is up.
  static Future<AppHarness> launchFailing(
    WidgetTester tester, {
    Duration savedAge = const Duration(days: 2),
  }) async {
    final app = PullToRefreshDriver.backendApp(savedAge: savedAge)
      ..reader.failNext(const MovieNetworkFailure());
    await app.pump(tester);
    await tester.pump();
    return app;
  }

  /// Reports a new failure straight to the notices, as the movie list does.
  static void report(
    WidgetTester tester, [
    MovieLoadFailure failure = const MovieServerFailure(503),
  ]) {
    final now = DateTime(2026, 12, 29);
    tester
        .element(find.byType(MaterialApp))
        .read<MovieRefreshNotices>()
        .report(MovieRefreshNotice(failure, savedAt: now, reportedAt: now));
  }

  /// Lets a leaving notice finish fading out and be removed, with a fade's
  /// margin for the frames the switch takes.
  static Future<void> fadeOut(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(AppMotion.fade);
    await tester.pump(AppMotion.fade);
  }
}
