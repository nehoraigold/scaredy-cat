import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// A saved session with only the fields a test names: by default movie
/// `test-Movie`, playing at 1:00, with nothing warned.
SavedSession buildSavedSession({
  String movieId = 'test-Movie',
  Duration position = const Duration(minutes: 1),
  DateTime? savedAt,
  bool isPlaying = true,
  WarnedScares warned = WarnedScares.none,
}) => SavedSession(
  movieId: movieId,
  position: position,
  savedAt: savedAt ?? DateTime.utc(2026, 12, 29, 20),
  isPlaying: isPlaying,
  warned: warned,
);
