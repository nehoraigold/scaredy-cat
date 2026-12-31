/// What the Movie page may reveal about a movie's scares before it's watched.
final class MoviePageVisibility {
  const MoviePageVisibility({
    required this.showsCounts,
    required this.showsScareTimes,
    required this.listStartsOpen,
  });

  final bool showsCounts;
  final bool showsScareTimes;
  final bool listStartsOpen;
}
