/// One line of movie details: the [visible] text and the [spoken] label
/// screen readers hear instead.
final class MovieDetailLine {
  const MovieDetailLine({required this.visible, required this.spoken});

  final String visible;
  final String spoken;
}
