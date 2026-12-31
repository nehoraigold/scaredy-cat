import 'package:flutter_test/flutter_test.dart';

import 'source_file.dart';

final _sources = SourceFile.allUnder('lib');

SourceFile _file(String libPath) =>
    _sources.singleWhere((file) => file.libPath == libPath);

void main() {
  test('AC-45: nothing in lib/ reads autoDownloadFailure any more', () {
    final readers = [
      for (final file in _sources)
        if (file.source.contains('autoDownloadFailure')) file.libPath,
    ];

    expect(readers, isEmpty);
  });

  test('AC-46: the movie list reports through RefreshFailureReporter, never '
      'the notices holder', () {
    final controller = _file('application/movies/movie_list_controller.dart');
    final imports = controller.imports.map((uri) => uri.toString());

    expect(imports, contains(endsWith('/refresh_failure_reporter.dart')));
    expect(imports, isNot(contains(endsWith('/movie_refresh_notices.dart'))));
  });

  test('AC-46: intl is imported only under lib/ui/formatting/', () {
    final importers = [
      for (final file in _sources)
        if (file.importedPackages.any((uri) => uri.startsWith('package:intl/')))
          file.libPath,
    ];

    expect(importers, isNotEmpty);
    for (final path in importers) {
      expect(
        path == 'main.dart' || path.startsWith('ui/formatting/'),
        isTrue,
        reason: path,
      );
    }
  });

  test('AC-46: MovieListAge has no Flutter import', () {
    final age = _file('domain/movies/movie_list_age.dart');

    expect(
      age.importedPackages,
      isNot(contains(startsWith('package:flutter'))),
    );
  });
}
