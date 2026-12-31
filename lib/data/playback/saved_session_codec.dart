import 'dart:convert';

import 'package:scaredy_cat/data/storage/utc_timestamp.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/warnings/due_jump_scare.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// The one home of the saved session's JSON format. Durations are whole
/// microseconds, because rounding [DueJumpScare.beforeStart] to zero would
/// silence a scare at 0:00:00.
final class SavedSessionCodec {
  const SavedSessionCodec();

  static const _movieId = 'movieId';
  static const _position = 'position';
  static const _savedAt = 'savedAt';
  static const _isPlaying = 'isPlaying';
  static const _warnedThrough = 'warnedThrough';
  static const _warnedByNotification = 'warnedByNotification';

  String encode(SavedSession session) => jsonEncode({
    _movieId: session.movieId,
    _position: session.position.inMicroseconds,
    _savedAt: UtcTimestamp.format(session.savedAt),
    _isPlaying: session.isPlaying,
    _warnedThrough: session.warned.through.inMicroseconds,
    _warnedByNotification: [
      for (final time in session.warned.byNotification) time.inMicroseconds,
    ],
  });

  /// Throws only [FormatException], for anything [encode] can't have written.
  SavedSession decode(String text) => switch (jsonDecode(text)) {
    {
      _movieId: final String movieId,
      _position: final Object position,
      _savedAt: final String savedAt,
      _isPlaying: final bool isPlaying,
      _warnedThrough: final Object through,
      _warnedByNotification: final List<Object?> byNotification,
    }
        when movieId.isNotEmpty =>
      SavedSession(
        movieId: movieId,
        position: _parseTime(position),
        savedAt: UtcTimestamp.parse(savedAt),
        isPlaying: isPlaying,
        warned: WarnedScares.restored(
          through: _parseTime(through, earliest: DueJumpScare.beforeStart),
          byNotification: byNotification.map(_parseTime).toSet(),
        ),
      ),
    _ => throw const FormatException('Not a saved session'),
  };

  static Duration _parseTime(
    Object? json, {
    Duration earliest = Duration.zero,
  }) => switch (json) {
    final int microseconds when microseconds >= earliest.inMicroseconds =>
      Duration(microseconds: microseconds),
    _ => throw const FormatException('Not a time in a movie'),
  };
}
