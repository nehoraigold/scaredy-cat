/// Reduces titles and descriptions to plain words, so they compare and sort
/// without regard to case, punctuation or a leading article.
abstract final class TitleText {
  static final _apostrophe = RegExp("['’]");
  static final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static final _leadingArticle = RegExp('^(the|a|an) ');

  static String words(String text) => text
      .toLowerCase()
      .replaceAll(_apostrophe, '')
      .replaceAll(_nonWord, ' ')
      .trim();

  static String withoutArticle(String title) =>
      words(title).replaceFirst(_leadingArticle, '');
}
