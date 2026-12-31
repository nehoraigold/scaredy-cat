import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/entity_tag.dart';

void main() {
  test('E-1: strong, weak and 512-character tags pass unchanged', () {
    final longest = '"${'a' * 510}"';
    for (final tag in ['"abc"', 'W/"abc"', 'abc', longest]) {
      expect(EntityTag.parse(tag), tag);
    }
  });

  test('E-1: missing, empty, too long or unsafe tags are rejected', () {
    final rejected = <String, String?>{
      'null': null,
      'empty': '',
      '513 characters': '"${'a' * 511}"',
      'space': '"a b"',
      'newline': '"a\nb"',
      'carriage return': '"a\rb"',
      'tab': '"a\tb"',
      'DEL': '"a\x7Fb"',
      'non-ASCII': '"café"',
    };
    rejected.forEach((name, tag) {
      expect(EntityTag.parse(tag), isNull, reason: name);
    });
  });
}
