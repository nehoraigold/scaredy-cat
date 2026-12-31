/// The one gate an ETag from the network passes before it is saved.
abstract final class EntityTag {
  static const _maxLength = 512;
  static final _visibleAscii = RegExp(r'^[\x21-\x7E]+$');

  /// Returns [header] unchanged when it is 1 to 512 visible ASCII
  /// characters, otherwise null. Whitespace and control characters would
  /// break the saved payload's header line.
  static String? parse(String? header) {
    if (header == null || header.length > _maxLength) return null;
    return _visibleAscii.hasMatch(header) ? header : null;
  }
}
