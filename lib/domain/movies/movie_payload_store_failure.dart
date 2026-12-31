/// Why a `MoviePayloadStore` call failed. Its implementations translate every
/// expected storage error into one of these subtypes.
sealed class MoviePayloadStoreFailure implements Exception {
  const MoviePayloadStoreFailure();
}

final class MoviePayloadReadFailure extends MoviePayloadStoreFailure {
  const MoviePayloadReadFailure();
}

final class MoviePayloadWriteFailure extends MoviePayloadStoreFailure {
  const MoviePayloadWriteFailure();
}
