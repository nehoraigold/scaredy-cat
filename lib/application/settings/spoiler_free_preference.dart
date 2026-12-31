import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';

/// Whether the app hides what a viewer doesn't need to brace for the next
/// scare. Off until the user turns it on.
final class SpoilerFreePreference extends StoredChoice<bool> {
  SpoilerFreePreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'spoiler_free';

  bool _hasLoaded = false;

  /// What the switch shows: off until a stored choice is read.
  bool get isOn => choice ?? false;

  /// What screens may reveal. Until the choice is known it hides everything
  /// spoiler-free hides, so a slow read never flashes a spoiler.
  ScareVisibility get visibility =>
      ScareVisibility.preset(isSpoilerFree: isOn || !_isChoiceKnown);

  bool get _isChoiceKnown => _hasLoaded || choice != null;

  /// Notifies even when nothing was stored, because [visibility] changes then
  /// too. The read can end after the app is unmounted, when nothing listens.
  @override
  Future<void> load() async {
    await super.load();
    _hasLoaded = true;
    if (hasListeners) notifyListeners();
  }
}
