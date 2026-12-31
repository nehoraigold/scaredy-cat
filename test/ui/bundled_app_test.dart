import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/formatting/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_asset_bundle.dart';
import '../fakes/fake_background_warning_permission.dart';
import '../fakes/fake_one_shot_timer.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_screen_wake_lock.dart';
import '../fakes/recording_tap_feedback.dart';
import '../fakes/recording_warning_test_sender.dart';
import '../fakes/test_movie_list_sources.dart';

ScaredyCatApp _app(MovieReader movieReader) => ScaredyCatApp(
  movieListSources: TestMovieListSources.bundled(movieReader),
  createPlaybackClock: FakePlaybackClock.new,
  jumpScareAlert: RecordingJumpScareAlert(),
  hapticDevice: RecordingHapticDevice(),
  tapFeedback: RecordingTapFeedback(),
  backgroundWarningPermission: FakeBackgroundWarningPermission(),
  backgroundWarningScheduler: RecordingBackgroundWarningScheduler(),
  warningTestSender: RecordingWarningTestSender(),
  warningDestination: WarningDestination.none,
  createAppVisibility: FakeAppVisibility.new,
  createAppUse: FakeAppUse.new,
  createAutoEndTimer: FakeOneShotTimer.new,
  preferenceStore: InMemoryPreferenceStore(),
  screenWakeLock: RecordingScreenWakeLock(),
);

void main() {
  const key = BundledMovieReader.defaultAssetKey;
  const titles = ['The Haunting', 'Quiet Film'];
  final dataFailureMessage = MovieLoadFailureMessage.of(
    const MovieDataFailure(),
  ).title;

  Future<void> pumpBundledApp(WidgetTester tester, FakeAssetBundle bundle) =>
      tester.pumpWidget(
        _app(
          BundledMovieReader(
            bundle: bundle,
            decoder: const InlineMovieListDecoder(),
          ),
        ),
      );

  testWidgets('AC-20: the bundled app shows the bundled movies', (
    tester,
  ) async {
    await pumpBundledApp(
      tester,
      FakeAssetBundle({key: MoviePayloads.twoMovies}),
    );
    await tester.pumpAndSettle();

    for (final title in titles) {
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('AC-21: the backend app still shows the backend movies', (
    tester,
  ) async {
    final reader = MockBackend.respondingBytes(MoviePayloads.twoMovies);

    await tester.pumpWidget(_app(reader));
    await tester.pumpAndSettle();

    for (final title in titles) {
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('AC-22: a missing file shows the data error and Retry', (
    tester,
  ) async {
    await pumpBundledApp(tester, FakeAssetBundle());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(dataFailureMessage), findsOneWidget);
    expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);
  });

  testWidgets('#279 AC-18: an old top-level array shows the data error', (
    tester,
  ) async {
    final oldShape = MoviePayloads.encode(MoviePayloads.twoMoviesJson);
    await tester.pumpWidget(_app(MockBackend.respondingBytes(oldShape)));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(dataFailureMessage), findsOneWidget);
    expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);
  });

  testWidgets('AC-23: Retry shows the movies once the file is there', (
    tester,
  ) async {
    final bundle = FakeAssetBundle();
    await pumpBundledApp(tester, bundle);
    await tester.pumpAndSettle();

    bundle.put(key, MoviePayloads.twoMovies);
    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await tester.pumpAndSettle();

    for (final title in titles) {
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('AC-24: an empty file shows the empty state, not an error', (
    tester,
  ) async {
    await pumpBundledApp(
      tester,
      FakeAssetBundle({key: MoviePayloads.emptyList}),
    );
    await tester.pumpAndSettle();

    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
    expect(find.text(dataFailureMessage), findsNothing);
  });
}
