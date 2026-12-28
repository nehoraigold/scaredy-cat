import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

List<File> _dartFiles(String folder) => [
  for (final entity in Directory(folder).listSync(recursive: true))
    if (entity is File && entity.path.endsWith('.dart')) entity,
];

List<File> _allFiles(List<String> folders) => [
  for (final folder in folders)
    for (final entity in Directory(folder).listSync(recursive: true))
      if (entity is File) entity,
];

void main() {
  test('AC-30: the export folder is ignored, the choices file is not', () {
    final ignored = LineSplitter.split(File('.gitignore').readAsStringSync())
        .map((line) => line.trim())
        .toList();

    expect(ignored, contains('/movie_export/'));
    expect(ignored.where((line) => line.contains('tmdb_choices')), isEmpty);
    expect(ignored.where((line) => line.startsWith('/tool')), isEmpty);
  });

  test('AC-31: no TMDB token and no seed file is committed', () {
    // TMDB read access tokens are JWTs, which start with this header.
    final jwt = RegExp(r'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}');
    for (final file in _allFiles(['tool', 'test', 'docs'])) {
      expect(file.uri.pathSegments.last, isNot('seed.json'), reason: file.path);
      if (file.path.endsWith('.png')) continue;
      final text = utf8.decode(file.readAsBytesSync(), allowMalformed: true);
      expect(jwt.hasMatch(text), isFalse, reason: file.path);
    }
  });

  test('AC-32: the architecture doc has the seed export rule', () {
    expect(
      File('docs/ARCHITECTURE.md').readAsStringSync(),
      contains(
        'The backend seed file is written only by `tool/export_movies.dart`',
      ),
    );
  });

  test('AC-33: only the entry point builds a real HTTP client', () {
    final realClient = RegExp(r'\b(http\.)?(Client|IOClient)\(\)|Client\.new');
    for (final file in [
      ..._dartFiles('tool/movie_data'),
      ..._dartFiles('test/tooling/movie_data'),
    ]) {
      expect(
        realClient.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
    expect(
      File('tool/export_movies.dart').readAsStringSync(),
      // Split, so this file doesn't match its own check.
      contains(
        'http.Client'
        '.new',
      ),
    );
  });
}
