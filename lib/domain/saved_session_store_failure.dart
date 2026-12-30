/// Why a `SavedSessionStore` call failed. Its implementations translate every
/// expected storage error into one of these subtypes.
sealed class SavedSessionStoreFailure implements Exception {
  const SavedSessionStoreFailure();
}

final class SavedSessionReadFailure extends SavedSessionStoreFailure {
  const SavedSessionReadFailure();
}

final class SavedSessionWriteFailure extends SavedSessionStoreFailure {
  const SavedSessionWriteFailure();
}
