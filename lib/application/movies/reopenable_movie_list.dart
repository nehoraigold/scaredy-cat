/// A movie list that catches up when the app comes back on screen.
abstract interface class ReopenableMovieList {
  /// When the last download started, or null before the first.
  DateTime? get lastDownloadAttemptAt;

  /// Shows the list an automatic download is holding, if any.
  void showLatest();

  /// Downloads and holds the result for [showLatest]. With no list on screen
  /// it loads one instead. Joins a load or download already running. Never
  /// throws.
  Future<void> refreshAutomatically();
}
