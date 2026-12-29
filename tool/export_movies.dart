import 'dart:io';

import 'package:http/http.dart' as http;

import 'movie_data/atomic_file.dart';
import 'movie_data/cached_tmdb_directors.dart';
import 'movie_data/cached_tmdb_search.dart';
import 'movie_data/director_matcher.dart';
import 'movie_data/export_report.dart';
import 'movie_data/film_export.dart';
import 'movie_data/movie_site.dart';
import 'movie_data/seed_export.dart';
import 'movie_data/seed_file.dart';
import 'movie_data/tmdb_api.dart';
import 'movie_data/tmdb_choices.dart';
import 'movie_data/tmdb_failure.dart';
import 'movie_data/tmdb_resolver.dart';

const _tokenVariable = 'TMDB_API_KEY';
const _usage =
    'Usage: $_tokenVariable=<TMDB API Read Access Token> '
    'dart run tool/export_movies.dart';

/// Exports every wheresthejump.com film to `movie_export/seed.json` for the
/// backend, and lists what needs the owner in `movie_export/review.json`.
Future<void> main(List<String> arguments) async {
  exitCode = await exportMovies(
    arguments,
    Platform.environment,
    http.Client.new,
  );
}

/// The whole export, with its inputs passed in so tests run it offline.
/// Returns the exit code. The token is read only from the environment, so it
/// stays out of shell history.
Future<int> exportMovies(
  List<String> arguments,
  Map<String, String> environment,
  http.Client Function() newClient, {
  String workFolder = 'movie_export',
  String choicesPath = 'tool/movie_data/tmdb_choices.json',
}) async {
  final token = environment[_tokenVariable]?.trim() ?? '';
  if (arguments.isNotEmpty || token.isEmpty) return _fail(_usage);
  final choices = _readChoices(choicesPath);
  if (choices == null) return 1;
  final client = newClient();
  try {
    return await _export(client, token, choices, workFolder);
  } finally {
    client.close();
  }
}

/// Null, with the reason already printed, when the choices can't be read.
TmdbChoices? _readChoices(String path) {
  try {
    return TmdbChoices.parse(File(path).readAsStringSync());
  } on Exception catch (error) {
    final reason = _reasonFor(error);
    if (reason == null) rethrow;
    _fail('$path: $reason');
    return null;
  }
}

Future<int> _export(
  http.Client client,
  String token,
  TmdbChoices choices,
  String workFolder,
) async {
  try {
    final export = _compose(client, token, choices, workFolder);
    _write(await export.run(), workFolder);
    return 0;
  } on Exception catch (error) {
    final reason = _reasonFor(error);
    if (reason == null) rethrow;
    return _fail('Export stopped: $reason');
  }
}

/// Why the export stopped, or null for an error it doesn't expect.
String? _reasonFor(Exception error) => switch (error) {
  TmdbFailure(:final message) => message,
  FormatException(:final message) => message,
  http.ClientException(:final message) => message,
  IOException() => '$error',
  _ => null,
};

SeedExport _compose(
  http.Client client,
  String token,
  TmdbChoices choices,
  String workFolder,
) {
  final site = MovieSite(
    client: client,
    cache: Directory('$workFolder/pages'),
    cacheLifetime: null,
  );
  final tmdb = TmdbApi(client, token);
  final resolver = TmdbResolver(
    CachedTmdbSearch(tmdb, File('$workFolder/tmdb_answers.json')),
    DirectorMatcher(
      CachedTmdbDirectors(tmdb, File('$workFolder/tmdb_directors.json')),
    ),
    choices,
  );
  final film = FilmExport(site, resolver);
  return SeedExport(site, film, choices, stdout.writeln);
}

void _write(ExportReport report, String workFolder) {
  final seed = File('$workFolder/seed.json');
  final review = File('$workFolder/review.json');
  AtomicFile.write(seed, SeedFile(report.movies).render());
  AtomicFile.write(review, report.renderReview());
  stdout.writeln(
    '${report.summary}\nSeed: ${seed.path}\nReview: ${review.path}',
  );
}

int _fail(String message) {
  stderr.writeln(message);
  return 1;
}
