/// When a saved movie list is old enough that a failed automatic refresh is
/// worth telling the user about.
abstract final class MovieListAge {
  static const staleAfter = Duration(hours: 24);

  /// True when [savedAt] is [staleAfter] or more before [now]. A clock moved
  /// back gives a negative age, which is never stale.
  static bool isStale({required DateTime savedAt, required DateTime now}) =>
      now.difference(savedAt) >= staleAfter;
}
