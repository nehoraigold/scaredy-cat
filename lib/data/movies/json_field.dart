abstract final class JsonField {
  static String? optionalString(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        null => null,
        final String text => text,
        _ => throw FormatException('"$key" must be a string'),
      };

  /// Like [optionalString], but trimmed, and blank text counts as missing.
  static String? optionalText(Map<String, Object?> json, String key) =>
      switch (optionalString(json, key)?.trim()) {
        null || '' => null,
        final text => text,
      };
}
