import 'package:scaredy_cat/domain/playback/restored_session.dart';

/// Playback that can continue a session an earlier run of the app saved.
abstract interface class RestorablePlayback {
  Duration get leadTime;

  /// Continues [session], and if it plays, warns at once about a scare whose
  /// warning is due. Call it before selecting the movie, so playback is never
  /// seen as not started, which would remove the saved session.
  void restore(RestoredSession session);
}
