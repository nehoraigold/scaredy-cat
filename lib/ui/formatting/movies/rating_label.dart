/// The words for a movie's US age rating.
abstract final class RatingLabel {
  static const ratedPrefix = 'Rated ';
  static const notRated = 'Not rated';

  static const _notRatedCode = 'NR';

  /// "Rated" is there so a lone "R" isn't a riddle.
  static String of(String certification) =>
      switch (certification.toUpperCase()) {
        _notRatedCode => notRated,
        final code => '$ratedPrefix$code',
      };
}
