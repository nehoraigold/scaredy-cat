import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/movies/movie_sort_filter.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/application/warnings/preferred_scare_warnings.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_results.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/navigation/routes/start_background_warning_check.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/fake_background_warning_permission.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/movie_builder.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_tap_feedback.dart';

final testMovie = buildMovie(
  title: 'The Haunting',
  jumpScares: const [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'Door slams',
      type: JumpScareType.major,
    ),
  ],
);

/// Pumps [child] inside a `material_ui` [MaterialApp] that provides
/// [selection], [movieSearch] (a new closed one by default), [buildInfo],
/// [scareVisibility], the [MovieResults] of [movies], a [PlaybackController]
/// over fakes and what the Movie page's warning cards read (no background
/// warnings), and returns that controller. [builder] is the [MaterialApp]'s,
/// such as a [Theme] above its Navigator.
///
/// The providers get these objects through `.value` so they never dispose
/// what they didn't create. The harness disposes what it builds after the
/// test, and a caller that passes [selection] keeps ownership of it.
Future<PlaybackController> pumpInMaterialApp(
  WidgetTester tester,
  Widget child, {
  MovieSelection? selection,
  MovieSearch? movieSearch,
  BuildInfo buildInfo = BuildInfo.unknown,
  ScareVisibility scareVisibility = ScareVisibility.everything,
  List<Movie> movies = const [],
  TransitionBuilder? builder,
}) async {
  final movieSelection = selection ?? _ownedSelection();
  final playback = PlaybackController(
    selection: movieSelection,
    clock: FakePlaybackClock(),
    warnings: PreferredScareWarnings(
      alert: RecordingJumpScareAlert(),
      leadTime: const AlwaysStoppedAnimation(Duration.zero),
      scareFilter: const AlwaysStoppedAnimation(ScareFilter.all),
    ),
  );
  addTearDown(playback.dispose);
  final search = movieSearch ?? _ownedSearch();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: movieSelection),
        ChangeNotifierProvider.value(value: search),
        ChangeNotifierProvider.value(value: playback),
        ChangeNotifierProvider(
          create: (_) => PlaybackDragController(
            playback: playback,
            feedback: RecordingTapFeedback(),
            appUse: FakeAppUse(),
          ),
        ),
        Provider<BuildInfo>.value(value: buildInfo),
        Provider<HapticDevice>.value(value: RecordingHapticDevice()),
        Provider<TapFeedback>.value(value: RecordingTapFeedback()),
        Provider<BackgroundWarningPermission>.value(
          value: FakeBackgroundWarningPermission(),
        ),
        ChangeNotifierProvider(create: startBackgroundWarningCheck),
        Provider<WarningDestination>.value(value: WarningDestination.none),
        Provider<ScareVisibility>.value(value: scareVisibility),
        ChangeNotifierProvider(create: (_) => MovieSortFilter()),
        _movieResults(movies),
        ChangeNotifierProvider(
          create: (_) => BackSkipPreference(InMemoryPreferenceStore()),
        ),
        ChangeNotifierProvider(
          create: (_) => ForwardSkipPreference(InMemoryPreferenceStore()),
        ),
        ChangeNotifierProvider(
          create: (_) => WarningTestResultPreference(InMemoryPreferenceStore()),
        ),
        ChangeNotifierProvider(
          create: (_) => WarningTestOfferDismissal(InMemoryPreferenceStore()),
        ),
      ],
      child: MaterialApp(
        builder: builder,
        home: Scaffold(body: child),
      ),
    ),
  );
  return playback;
}

// Over a fixed list instead of the app's MovieListController.
SingleChildWidget _movieResults(List<Movie> movies) =>
    ProxyProvider3<MovieSearch, MovieSortFilter, ScareVisibility, MovieResults>(
      update: (_, search, sortFilter, visibility, _) => MovieResults.of(
        movies,
        query: search.query,
        choice: sortFilter.choice,
        showsScareCounts: visibility.moviesList.showsCounts,
      ),
    );

/// Pumps [widget] through [pumpInMaterialApp] and checks that it throws
/// nothing, such as a layout overflow, and shows [visible].
Future<void> expectRendersCleanly(
  WidgetTester tester,
  Widget widget,
  Finder visible, {
  List<Movie> movies = const [],
}) async {
  await pumpInMaterialApp(tester, widget, movies: movies);

  expect(tester.takeException(), isNull);
  expect(visible, findsWidgets);
}

MovieSearch _ownedSearch() {
  final search = MovieSearch();
  addTearDown(search.dispose);
  return search;
}

MovieSelection _ownedSelection() {
  final selection = MovieSelection();
  addTearDown(selection.dispose);
  return selection;
}
