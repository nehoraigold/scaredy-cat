/// Reduces titles and descriptions to plain words, so they compare and sort
/// without regard to case, punctuation or a leading article.
abstract final class TitleText {
  static final _apostrophe = RegExp("['’]");
  static final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static const _superscripts = '⁰¹²³⁴⁵⁶⁷⁸⁹';
  static final _superscript = RegExp('[$_superscripts]');
  static final _leadingArticle = RegExp('^(the|a|an) ');

  static String words(String text) => text
      .toLowerCase()
      .replaceAllMapped(_superscript, _plainDigit)
      .replaceAll(_apostrophe, '')
      .replaceAll(_nonWord, ' ')
      .trim();

  // TMDB writes sequels like "Alien³", where the site has "Alien 3".
  static String _plainDigit(Match match) =>
      ' ${_superscripts.indexOf(match[0]!)}';

  static String withoutArticle(String title) =>
      words(title).replaceFirst(_leadingArticle, '');
}
