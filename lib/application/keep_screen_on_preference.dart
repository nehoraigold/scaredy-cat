import 'package:scaredy_cat/application/stored_choice.dart';

/// Whether the screen stays on while the movie plays. Off until the user
/// turns it on, because it uses battery and adds light in a dark theater.
final class KeepScreenOnPreference extends StoredChoice {
  KeepScreenOnPreference(super.store) : super(key: key);

  static const String key = 'keep_screen_on';

  bool get isOn => choice ?? false;
}
