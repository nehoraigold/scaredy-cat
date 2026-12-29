import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/cached_tmdb_directors.dart';
import 'export_samples.dart';

void main() {
  late Directory folder;
  late File cache;
  late FakeTmdbDirectors inner;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('tmdb_directors');
    cache = File('${folder.path}/tmdb_directors.json');
    inner = FakeTmdbDirectors({
      348: ['Ridley Scott'],
    });
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('asks TMDB once per film, across runs', () async {
    for (var run = 1; run <= 2; run++) {
      final directors = CachedTmdbDirectors(inner, cache);
      expect(await directors.directorsOf(348), ['Ridley Scott']);
      expect(await directors.directorsOf(1), isEmpty);
    }

    expect(inner.calls, [348, 1]);
  });

  test('a broken cache is a FormatException', () async {
    for (final json in ['[]', '{"348": "Ridley Scott"}', '{"348": [1]}']) {
      cache.writeAsStringSync(json);
      await expectLater(
        () => CachedTmdbDirectors(inner, cache).directorsOf(348),
        throwsFormatException,
        reason: json,
      );
    }
  });
}
