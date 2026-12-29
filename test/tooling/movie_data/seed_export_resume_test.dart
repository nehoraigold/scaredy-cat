import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../tool/movie_data/director_matcher.dart';
import '../../../tool/movie_data/export_report.dart';
import '../../../tool/movie_data/film_export.dart';
import '../../../tool/movie_data/movie_site.dart';
import '../../../tool/movie_data/seed_export.dart';
import '../../../tool/movie_data/tmdb_choices.dart';
import '../../../tool/movie_data/tmdb_resolver.dart';
import 'export_samples.dart';

final _films = [
  for (var number = 1; number <= 5; number++)
    ExportSamples.listing('film-$number', title: 'Film $number'),
];

final _tmdb = FakeTmdbSearch(
  byTitle: {
    for (final (index, film) in _films.indexed)
      film.title: [ExportSamples.candidate(index + 1, title: film.title)],
  },
);

void main() {
  late Directory cache;
  late List<Uri> requests;
  late List<Duration> waits;
  final now = DateTime(2026);

  setUp(() {
    cache = Directory.systemTemp.createTempSync('seed_export');
    File('${cache.path}/full-movie-list.html')
        .writeAsStringSync(ExportSamples.index(_films));
    requests = [];
    waits = [];
  });
  tearDown(() => cache.deleteSync(recursive: true));

  Future<ExportReport> run({
    Future<void> Function(Duration)? wait,
    Set<Uri> failing = const {},
  }) {
    final site = MovieSite(
      client: MockClient((request) async {
        requests.add(request.url);
        if (failing.contains(request.url)) return http.Response('', 500);
        return ExportSamples.response(ExportSamples.page());
      }),
      cache: cache,
      wait: wait ?? (delay) async => waits.add(delay),
      now: () => now,
      cacheLifetime: null,
    );
    final choices = TmdbChoices.parse('{}');
    final film = FilmExport(
      site,
      TmdbResolver(_tmdb, DirectorMatcher(FakeTmdbDirectors()), choices),
    );
    return SeedExport(site, film, choices, (_) {}).run();
  }

  test('AC-3: a run stopped after 3 films resumes with film 4', () async {
    var turns = 0;
    await expectLater(
      run(
        wait: (_) async {
          if (++turns == 3) throw StateError('stopped');
        },
      ),
      throwsStateError,
    );
    expect(requests, [for (final film in _films.take(3)) film.url]);

    requests.clear();
    final report = await run();

    expect(requests, [_films[3].url, _films[4].url]);
    expect(waits, [MovieSite.crawlDelay, MovieSite.crawlDelay]);
    expect(report.movies, hasLength(5));
  });

  test('AC-22: a rerun downloads only the page that failed', () async {
    final first = await run(failing: {_films[1].url});
    expect(first.unreadablePages.single.url, _films[1].url);
    expect(first.unreadablePages.single.reason, contains('500'));

    requests.clear();
    final second = await run();

    expect(requests, [_films[1].url]);
    expect(second.unreadablePages, isEmpty);
  });
}
