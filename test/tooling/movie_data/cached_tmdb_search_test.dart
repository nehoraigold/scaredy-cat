import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/cached_tmdb_search.dart';
import 'export_samples.dart';

void main() {
  late Directory folder;
  late File cache;
  late FakeTmdbSearch inner;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('tmdb_cache');
    cache = File('${folder.path}/tmdb_answers.json');
    inner = FakeTmdbSearch(
      byTitle: {
        'Alien': [ExportSamples.candidate(348)],
      },
    );
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('AC-19: asks TMDB once per title and year, across runs', () async {
    final first = await CachedTmdbSearch(inner, cache).search('Alien');
    final search = CachedTmdbSearch(inner, cache);
    final again = await search.search('Alien');
    await search.search('Alien');

    expect(inner.calls, [('Alien', null)]);
    expect([for (final it in again) it.toJson()], [first.single.toJson()]);
  });

  test('AC-19: a different year is a different question', () async {
    final search = CachedTmdbSearch(inner, cache);
    await search.search('Alien', year: '1979');
    await search.search('Alien');
    await search.search('Alien', year: '1979');

    expect(inner.calls, [('Alien', '1979'), ('Alien', null)]);
  });

  test('AC-19: an empty answer is cached too', () async {
    await CachedTmdbSearch(inner, cache).search('Nothing');
    await CachedTmdbSearch(inner, cache).search('Nothing');

    expect(inner.calls, hasLength(1));
  });

  test('AC-4: ignores a write that was interrupted', () async {
    File('${cache.path}.tmp').writeAsStringSync('{"["Alien",null]":[');

    await CachedTmdbSearch(inner, cache).search('Alien');

    expect(inner.calls, hasLength(1));
    expect(cache.existsSync(), isTrue);
    expect(File('${cache.path}.tmp').existsSync(), isFalse);
  });

  test('a cached answer that is not a list is a FormatException', () {
    cache.writeAsStringSync('{"[\\"Alien\\",null]": 348}');

    expect(
      CachedTmdbSearch(inner, cache).search('Alien'),
      throwsFormatException,
    );
  });
}
