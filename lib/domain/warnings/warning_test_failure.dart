/// Why a test background warning couldn't be sent.
sealed class WarningTestFailure implements Exception {
  const WarningTestFailure();
}

/// The platform refused the test, or background warnings already failed
/// earlier in this session.
final class WarningTestNotSent extends WarningTestFailure {
  const WarningTestNotSent();
}
