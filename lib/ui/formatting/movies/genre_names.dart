/// The names of a movie's genres as the app shows them.
abstract final class GenreNames {
  static const maxShown = 3;

  /// The first [maxShown] of [genres], each word's first letter capitalized.
  static List<String> of(List<String> genres) =>
      genres.take(maxShown).map(_capitalizeWords).toList();

  static String _capitalizeWords(String name) =>
      name.split(' ').map(_capitalize).join(' ');

  static String _capitalize(String word) =>
      word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);
}
