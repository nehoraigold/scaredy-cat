import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/latest_session_save.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/session_keeper.dart';
import 'package:scaredy_cat/data/preference_saved_session_store.dart';
import 'package:scaredy_cat/domain/preference_store.dart';

/// The [SessionKeeper] that saves the running session. It goes below the
/// [PlaybackController] provider, which it reads.
abstract final class SessionKeeperProviders {
  static List<SingleChildWidget> build(
    PreferenceStore preferenceStore, {
    required DateTime Function() now,
  }) => [
    // Read by nothing: it lives for its side effects and its lifetime.
    Provider(
      lazy: false,
      create: (context) => SessionKeeper(
        playback: context.read<PlaybackController>(),
        save: LatestSessionSave(PreferenceSavedSessionStore(preferenceStore)),
        now: now,
      ),
      dispose: (_, SessionKeeper keeper) => keeper.dispose(),
    ),
  ];
}
