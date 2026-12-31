import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/restored_session.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';

final _savedAt = DateTime.utc(2026, 12, 29, 20);
final _scares = [seconds(120), seconds(300)];

Movie _movie({Duration? runtime, List<Duration>? scares}) =>
    movieWithScaresAt('Movie', scares ?? _scares, runtime: runtime);

/// [movie] saved [isPlaying] or not at [position] and resolved right then.
RestoredSession? _resolve(
  Movie movie,
  Duration position, {
  bool isPlaying = true,
}) => RestoredSession.of(
  buildSavedSession(
    position: position,
    isPlaying: isPlaying,
    savedAt: _savedAt,
  ),
  movie,
  now: _savedAt,
);

void main() {
  test('#402 AC-3: a playing session moves on with the clock, never back', () {
    final playing = buildSavedSession(savedAt: _savedAt);
    final paused = buildSavedSession(savedAt: _savedAt, isPlaying: false);

    expect(playing.positionAt(_savedAt), seconds(60));
    expect(playing.positionAt(_savedAt.add(seconds(30))), seconds(90));
    expect(
      playing.positionAt(_savedAt.subtract(const Duration(minutes: 10))),
      seconds(60),
    );
    expect(
      paused.positionAt(_savedAt.add(const Duration(days: 30))),
      seconds(60),
    );
  });

  group('#402 AC-27: a session is over', () {
    test('at the runtime, playing or paused', () {
      final movie = _movie(runtime: const Duration(minutes: 10));

      for (final isPlaying in [true, false]) {
        expect(_resolve(movie, seconds(599), isPlaying: isPlaying), isNotNull);
        expect(_resolve(movie, seconds(600), isPlaying: isPlaying), isNull);
      }
    });

    test('at the last scare when that is after the runtime', () {
      final movie = _movie(runtime: const Duration(minutes: 4));

      expect(_resolve(movie, seconds(299)), isNotNull);
      expect(_resolve(movie, seconds(300)), isNull);
    });

    test('with no runtime and playing, at the last scare', () {
      expect(_resolve(_movie(), seconds(299)), isNotNull);
      expect(_resolve(_movie(), seconds(300)), isNull);
    });

    test('with no runtime and paused, never', () {
      expect(_resolve(_movie(), seconds(480), isPlaying: false), isNotNull);
    });

    test('with no runtime and no scares, unless it is paused', () {
      final movie = _movie(scares: []);

      expect(_resolve(movie, seconds(60)), isNull);
      expect(_resolve(movie, seconds(60), isPlaying: false), isNotNull);
    });
  });

  test('scares up to the restored position never warn', () {
    final session = RestoredSession.of(
      buildSavedSession(savedAt: _savedAt),
      _movie(),
      now: _savedAt.add(seconds(90)),
    );

    expect(session?.position, seconds(150));
    expect(session?.warned.through, seconds(150));
  });

  test('taking back changes only what notifications warn about', () {
    final session = RestoredSession.of(
      buildSavedSession(
        savedAt: _savedAt,
        warned: WarnedScares.none.withNotifications(_scares.toSet()),
      ),
      _movie(),
      now: _savedAt.add(seconds(58)),
    );

    final taken = session?.takingBack(1, lead: seconds(3));

    expect(taken?.warned.byNotification, {seconds(120)});
    expect(taken?.warned.through, session?.warned.through);
    expect(taken?.movie, session?.movie);
    expect(taken?.position, session?.position);
    expect(taken?.isPlaying, isTrue);
  });
}
