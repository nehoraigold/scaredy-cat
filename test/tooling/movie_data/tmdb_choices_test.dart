import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/tmdb_choices.dart';

void main() {
  test('reads ids and skips by page name', () {
    final choices = TmdbChoices.parse('{"alien-1979": 348, "short": "skip"}');

    expect(choices.idFor('alien-1979'), 348);
    expect(choices.isSkipped('alien-1979'), isFalse);
    expect(choices.idFor('short'), isNull);
    expect(choices.isSkipped('short'), isTrue);
    expect(choices.idFor('other'), isNull);
    expect(choices.isSkipped('other'), isFalse);
    expect(choices.pages, ['alien-1979', 'short']);
  });

  test('AC-16: an empty object is valid', () {
    expect(TmdbChoices.parse('{}').pages, isEmpty);
  });

  test('AC-16: rejects anything but positive ids and "skip"', () {
    for (final value in ['0', '-3', '1.5', '"abc"', 'null', '"348"']) {
      expect(
        () => TmdbChoices.parse('{"alien-1979": $value}'),
        throwsFormatException,
        reason: value,
      );
    }
  });

  test('AC-16: rejects invalid JSON and other shapes', () {
    for (final source in ['{', '', '[]', '"skip"']) {
      expect(
        () => TmdbChoices.parse(source),
        throwsFormatException,
        reason: source,
      );
    }
  });

  test('AC-31: the committed choices file parses', () {
    final source = File('tool/movie_data/tmdb_choices.json').readAsStringSync();

    expect(() => TmdbChoices.parse(source), returnsNormally);
  });
}
