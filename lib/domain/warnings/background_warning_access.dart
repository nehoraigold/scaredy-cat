/// Whether the phone can warn about jump scares while the app is not in use.
enum BackgroundWarningAccess {
  unsupported,
  notRequested,
  allowed,
  denied;

  /// The phone could warn while the app is hidden, but isn't allowed to.
  bool get isOff => this == notRequested || this == denied;
}
