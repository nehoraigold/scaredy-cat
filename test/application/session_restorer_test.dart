import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/session_restorer.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/fake_saved_session_store.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/recording_restorable_playback.dart';
import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';

final _movie = movieWithScaresAt('Movie', [seconds(120), seconds(300)]);

void main() {
  late FakeSavedSessionStore store;
  late RecordingRestorablePlayback playback;
  late MovieSelection selection;

  setUp(() {
    store = FakeSavedSessionStore()..saved = buildSavedSession();
    playback = RecordingRestorablePlayback();
    selection = MovieSelection();
  });

  SessionRestorer restorer({
    Future<List<Movie>>? movies,
    Future<void>? warningsLoaded,
  }) {
    final restorer = SessionRestorer(
      store: store,
      movies: movies ?? Future.value([_movie]),
      warningsLoaded: warningsLoaded ?? Future.value(),
      scheduler: RecordingBackgroundWarningScheduler(),
      playback: playback,
      selection: selection,
      now: FakeWallClock().call,
    );
    addTearDown(restorer.dispose);
    return restorer;
  }

  test('restores playback before it selects the movie', () async {
    Movie? selectedOnRestore = _movie;
    playback.onRestore = () => selectedOnRestore = selection.value;

    restorer();
    await pumpEventQueue();

    expect(playback.restored.single.movie, _movie);
    expect(selectedOnRestore, isNull);
    expect(selection.value, _movie);
  });

  test('notifies once, when the restore is done', () async {
    final movies = Completer<List<Movie>>();
    final subject = restorer(movies: movies.future);
    final states = <(bool, Movie?)>[];
    subject.addListener(
      () => states.add((subject.isRestoring, subject.restoredMovie)),
    );
    await pumpEventQueue();
    expect(subject.isRestoring, isTrue);
    expect(states, isEmpty);

    movies.complete([_movie]);
    await pumpEventQueue();

    expect(states, [(false, _movie)]);
  });

  test('with nothing saved it is done without waiting for the list', () async {
    store.saved = null;
    final subject = restorer(movies: Completer<List<Movie>>().future);

    await pumpEventQueue();

    expect(subject.isRestoring, isFalse);
    expect(subject.restoredMovie, isNull);
    expect(playback.restored, isEmpty);
  });

  test('is done even after an unexpected error, so the list shows', () async {
    final errors = <Object>[];
    late Completer<void> warningsLoaded;
    late SessionRestorer subject;
    // Both are made in the zone: an error never crosses into another one.
    runZonedGuarded(() {
      warningsLoaded = Completer();
      subject = restorer(warningsLoaded: warningsLoaded.future);
    }, (error, _) => errors.add(error));
    await pumpEventQueue();

    warningsLoaded.completeError(StateError('unexpected'));
    await pumpEventQueue();

    expect(subject.isRestoring, isFalse);
    expect(errors.single, isStateError);
  });
}
