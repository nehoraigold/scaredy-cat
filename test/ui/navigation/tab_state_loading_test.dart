import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/app/scaredy_cat_app.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';
import 'package:scaredy_cat/domain/warning_destination.dart';
import 'package:scaredy_cat/ui/components/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/movie_search_button.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/fake_app_visibility.dart';
import '../../fakes/fake_background_warning_permission.dart';
import '../../fakes/fake_movie_reader.dart';
import '../../fakes/fake_one_shot_timer.dart';
import '../../fakes/fake_playback_clock.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/pending_movie_reader.dart';
import '../../fakes/recording_background_warning_scheduler.dart';
import '../../fakes/recording_haptic_device.dart';
import '../../fakes/recording_jump_scare_alert.dart';
import '../../fakes/recording_screen_wake_lock.dart';
import '../../fakes/recording_tap_feedback.dart';
import '../../fakes/recording_warning_test_sender.dart';
import '../../fakes/sample_movies.dart';
import '../../fakes/sequenced_movie_reader.dart';
import '../../fakes/test_movie_list_sources.dart';
import 'tab_state_harness.dart';

Future<void> _pumpApp(WidgetTester tester, MovieReader reader) async {
  await tester.pumpWidget(
    ScaredyCatApp(
      movieListSources: TestMovieListSources.bundled(reader),
      createPlaybackClock: FakePlaybackClock.new,
      jumpScareAlert: RecordingJumpScareAlert(),
      hapticDevice: RecordingHapticDevice(),
      tapFeedback: RecordingTapFeedback(),
      backgroundWarningPermission: FakeBackgroundWarningPermission(),
      backgroundWarningScheduler: RecordingBackgroundWarningScheduler(),
      warningTestSender: RecordingWarningTestSender(),
      warningDestination: WarningDestination.none,
      createAppVisibility: FakeAppVisibility.new,
      createAutoEndTimer: FakeOneShotTimer.new,
      preferenceStore: InMemoryPreferenceStore(),
      screenWakeLock: RecordingScreenWakeLock(),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('AC-10 (#216): while loading, search from Settings opens on '
      'Movies over the loading view', (tester) async {
    await _pumpApp(tester, PendingMovieReader());
    await tapTab(tester, 'Settings');

    await tester.tap(find.byType(MovieSearchButton));
    await tester.pump();
    await tester.pump(AppMotion.fade);

    expect(find.byType(MovieSearchField), findsOneWidget);
    expect(find.textContaining(MovieListLoadingView.message), findsOneWidget);
  });

  testWidgets(
    'E-6: a load that finishes while Settings shows is shown on return',
    (tester) async {
      final reader = PendingMovieReader();
      await _pumpApp(tester, reader);
      expect(find.textContaining(MovieListLoadingView.message), findsOneWidget);

      await tapTab(tester, 'Settings');
      reader.complete(SampleMovies.two);
      await tester.pump();
      await tapTab(tester, 'Movies');

      expect(find.textContaining(MovieListLoadingView.message), findsNothing);
      expect(find.text(SampleMovies.haunting.title), findsOneWidget);
    },
  );

  testWidgets('E-7: a load that fails while Settings shows can be retried', (
    tester,
  ) async {
    final pending = PendingMovieReader();
    final reader = SequencedMovieReader([
      pending,
      FakeMovieReader.returning(SampleMovies.two),
    ]);
    await _pumpApp(tester, reader);

    await tapTab(tester, 'Settings');
    pending.fail(const MovieNetworkFailure());
    await tester.pump();
    await tapTab(tester, 'Movies');
    expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);

    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await tester.pumpAndSettle();

    expect(find.text(SampleMovies.haunting.title), findsOneWidget);
    expect(reader.callCount, 2);
  });
}
