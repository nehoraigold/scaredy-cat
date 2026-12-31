import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_json_decoder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/movie_payloads.dart';

Movie _decodeWith(Map<String, Object?> extraFields) =>
    MovieJsonDecoder.decodeList(
      jsonEncode(
        MoviePayloads.withIds([
          {'title': 'A', ...extraFields},
        ]),
      ),
    ).single;

void main() {
  test('AC-22: a runtime decodes; a missing or null one is null', () {
    expect(
      _decodeWith({'runtime': '1:35:00'}).runtime,
      const Duration(hours: 1, minutes: 35),
    );
    expect(_decodeWith({}).runtime, isNull);
    expect(_decodeWith({'runtime': null}).runtime, isNull);
  });

  test('AC-23: a bad runtime is a FormatException', () {
    for (final runtime in <Object>['95', '1:35', '', 'abc', 95, '0:00:00']) {
      expect(
        () => _decodeWith({'runtime': runtime}),
        throwsFormatException,
        reason: '$runtime',
      );
    }
  });
}
