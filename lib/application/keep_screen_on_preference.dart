import 'package:scaredy_cat/application/stored_choice.dart';
import 'package:scaredy_cat/domain/preference_store.dart';

/// Whether the screen stays on while the movie plays. Off until the user
/// turns it on, because it uses battery and adds light in a dark theater.
final class KeepScreenOnPreference extends StoredChoice {
  KeepScreenOnPreference(PreferenceStore store) : super(store, key: key);

  static const String key = 'keep_screen_on';

  bool get isOn => choice ?? false;
}
