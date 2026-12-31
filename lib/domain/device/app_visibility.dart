/// Whether the app is on screen.
abstract interface class AppVisibility {
  bool get isVisible;

  /// Called on every change, until [dispose].
  set onChanged(void Function() listener);

  void dispose();
}
