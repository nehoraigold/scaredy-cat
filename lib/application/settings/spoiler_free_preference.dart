import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';

/// Whether the app hides what a viewer doesn't need to brace for the next
/// scare. On until the user turns it off, so a slow or failed read never
/// shows a spoiler.
final class SpoilerFreePreference extends StoredChoice<bool> {
  SpoilerFreePreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'spoiler_free';

  bool get isOn => choice ?? true;

  /// What screens may reveal.
  ScareVisibility get visibility => ScareVisibility.preset(isSpoilerFree: isOn);
}
