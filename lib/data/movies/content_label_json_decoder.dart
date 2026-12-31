import 'package:scaredy_cat/domain/movies/content_label.dart';

abstract final class ContentLabelJsonDecoder {
  /// Skips every entry it doesn't know, so a newer backend can send new
  /// categories to this version of the app.
  static Set<ContentLabel> decode(Object? json) => switch (json) {
    null => const {},
    final List<Object?> names => Set.unmodifiable({
      for (final label in ContentLabel.values)
        if (names.contains(_jsonName(label))) label,
    }),
    _ => throw const FormatException('"contentLabels" must be a JSON array'),
  };

  // Not label.name, so renaming the enum value can't break the format.
  static String _jsonName(ContentLabel label) => switch (label) {
    ContentLabel.gore => 'gore',
  };
}
