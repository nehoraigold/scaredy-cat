abstract final class JsonField {
  static String? optionalString(Map<String, Object?> json, String key) =>
      _string(json[key], '"$key"');

  /// Like [optionalString], but trimmed, and blank text counts as missing.
  static String? optionalText(Map<String, Object?> json, String key) =>
      _text(json[key], '"$key"');

  /// Entries trimmed, blank and null ones dropped; empty when the key is
  /// missing or null.
  static List<String> textList(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        null => const [],
        final List<Object?> items => List.unmodifiable([
          for (final item in items) ?_text(item, 'Each entry of "$key"'),
        ]),
        _ => throw FormatException('"$key" must be a JSON array'),
      };

  static String? _text(Object? value, String name) =>
      switch (_string(value, name)?.trim()) {
        null || '' => null,
        final text => text,
      };

  static String? _string(Object? value, String name) => switch (value) {
    null => null,
    final String text => text,
    _ => throw FormatException('$name must be a string'),
  };
}
