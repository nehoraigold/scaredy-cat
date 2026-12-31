/// Why a `PreferenceStore` call failed. Its implementations translate every
/// expected storage error into one of these subtypes.
sealed class PreferenceStoreFailure implements Exception {
  const PreferenceStoreFailure();
}

final class PreferenceReadFailure extends PreferenceStoreFailure {
  const PreferenceReadFailure();
}

final class PreferenceWriteFailure extends PreferenceStoreFailure {
  const PreferenceWriteFailure();
}
