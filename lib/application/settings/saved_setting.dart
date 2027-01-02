/// A setting that tells when a change to it is saved.
abstract interface class SavedSetting {
  /// The key it's stored under.
  String get name;

  /// Called after each choice made through `choose` is saved.
  set onSaved(void Function() listener);
}
