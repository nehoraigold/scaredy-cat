/// Whether the viewer is using the app: on screen, with nothing from the
/// system over it. The app switcher, Control Center and system prompts end it.
abstract interface class AppUse {
  bool get isInUse;

  /// Called on every change, until [dispose].
  set onChanged(void Function() listener);

  void dispose();
}
