import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../fakes/platform_call_recorder.dart';
import '../fakes/scare_at.dart';
import 'app_harness.dart';
import 'watch_movie.dart';

final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

final _android = TargetPlatformVariant.only(TargetPlatform.android);

Future<void> _tapNav(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(GlassTabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC-8, E-7: navigation, movie cards and Start give no haptic; only '
    'Watch Movie does',
    (tester) async {
      final app = AppHarness([_movie]);
      await app.pump(tester);

      await _tapNav(tester, appDestinations[1].label);
      await _tapNav(tester, appDestinations[0].label);
      await app.openMovie(tester, _movie.title);
      expect(app.tapFeedback.tapCount, 0);
      await openReadyScreen(tester);
      expect(app.tapFeedback.tapCount, 1);
      await tester.tap(find.text(ReadyScreen.startLabel));
      await tester.pumpAndSettle();

      expect(app.tapFeedback.tapCount, 1);
    },
  );

  testWidgets('EC-5: Try again in the error state is silent, with no haptic', (
    tester,
  ) async {
    final calls = PlatformCallRecorder.start(tester);
    final app = AppHarness([_movie]);
    app.reader.failNext(const MovieServerFailure(503));
    await app.pump(tester);

    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await tester.pumpAndSettle();

    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty);
    expect(app.tapFeedback.tapCount, 0);
  }, variant: _android);

  testWidgets('EC-5: the empty state has no button to tap', (tester) async {
    final app = AppHarness(const []);
    await app.pump(tester);

    final emptyState = find.widgetWithText(StatusView, MoviesScreen.emptyTitle);
    expect(emptyState, findsOneWidget);
    expect(
      find.descendant(of: emptyState, matching: find.byType(ButtonStyleButton)),
      findsNothing,
    );
    expect(app.tapFeedback.tapCount, 0);
  });
}
