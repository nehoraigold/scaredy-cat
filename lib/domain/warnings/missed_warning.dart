/// A jump scare warning that came too late to give, though the viewer could
/// expect it.
enum MissedWarning {
  /// The app froze, or the phone's clock jumped.
  whileInUse,

  /// No notification took the scare, though the viewer had allowed them.
  whileAway,
}
