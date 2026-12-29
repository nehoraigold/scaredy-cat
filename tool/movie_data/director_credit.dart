import 'title_text.dart';

/// Compares the site's director text, which may name several people, with
/// TMDB's list of names.
abstract final class DirectorCredit {
  static const _accented = {
    'a': 'àáâãäåāăą',
    'c': 'çćč',
    'd': 'ďđ',
    'e': 'èéêëēėęě',
    'g': 'ğ',
    'i': 'ìíîïīı',
    'l': 'ł',
    'n': 'ñńň',
    'o': 'òóôõöøōő',
    'r': 'ř',
    's': 'śşšș',
    't': 'ťțţ',
    'u': 'ùúûüūůű',
    'y': 'ýÿ',
    'z': 'źżž',
  };
  static final _plain = {
    for (final MapEntry(key: plain, value: letters) in _accented.entries)
      for (final letter in letters.split('')) letter: plain,
  };

  /// Whether the site's [credit] has the full name of any of [directors].
  /// One is enough, because the site sometimes leaves out a co-director.
  static bool namesAny(String credit, List<String> directors) {
    final credited = ' ${_words(credit)} ';
    return directors
        .map(_words)
        .any((name) => name.isNotEmpty && credited.contains(' $name '));
  }

  static String _words(String text) =>
      TitleText.words(text)
          .split('')
          .map((letter) => _plain[letter] ?? letter)
          .join();
}
