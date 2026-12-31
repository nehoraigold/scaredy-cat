/// Decides whether an error caught from a platform API is an expected
/// failure, which an adapter maps to its port's failure type, or a bug,
/// which it lets propagate.
final class PlatformErrorFilter {
  const PlatformErrorFilter({required this.isWeb});

  final bool isWeb;

  /// Browser errors reach Dart as JS values that don't implement
  /// [Exception], so on web anything that isn't a Dart [Error] is
  /// expected too (#180).
  bool isExpected(Object error) =>
      error is Exception || (isWeb && error is! Error);

  /// Runs [call], replacing an expected error with [failure] and letting a
  /// bug propagate unchanged.
  Future<T> guard<T>(Future<T> Function() call, Exception failure) async {
    try {
      return await call();
    } on Object catch (error) {
      if (!isExpected(error)) rethrow;
      throw failure;
    }
  }
}
