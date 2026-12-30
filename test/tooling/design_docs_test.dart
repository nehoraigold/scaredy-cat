import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'design_docs.dart';
import 'markdown_links.dart';
import 'text_expectations.dart';

const _components = 'docs/design/components.md';
const _movie = 'docs/design/screens/movie.md';
const _ready = 'docs/design/screens/ready.md';
const _paths = [_components, _movie, _ready];

const _componentsRow = '| [components](design/components.md) | Widgets |';
const _movieRow = '| [movie](design/screens/movie.md) | Movie |';
const _readyRow = '| [ready](design/screens/ready.md) | Ready |';

String _filesSection(List<String> lines) =>
    ['# Design', '## Files', ...lines, '## Tokens'].join('\n');

void main() {
  test('#397 AC-11: every design doc is linked from the Files table', () {
    final paths = designDocPaths();
    final design = File('docs/DESIGN.md').readAsStringSync();

    expect(paths, containsAll([_components, _ready]));
    expect(paths, [...paths]..sort());
    expect(paths, everyElement(endsWith('.md')));
    expect(docsMissingFromFilesTable(design, paths), isEmpty);
  });

  test('#397 AC-12: exactly the unlinked docs are missing', () {
    List<String> missingWith(List<String> rows) =>
        docsMissingFromFilesTable(_filesSection(rows), _paths);

    expect(missingWith([_componentsRow, _movieRow, _readyRow]), isEmpty);
    expect(missingWith([_componentsRow, _movieRow]), [_ready]);
    expect(missingWith([_componentsRow]), [_movie, _ready]);
    expect(missingWith([_movieRow, _readyRow]), [_components]);
  });

  test('#397 AC-13: a link outside the Files table does not count', () {
    const link = 'See [movie](design/screens/movie.md).';
    final files = _filesSection([_componentsRow]);

    for (final design in [
      '$link\n$files',
      _filesSection([link, _componentsRow]),
      '$files\n$_movieRow',
    ]) {
      expect(docsMissingFromFilesTable(design, [_components, _movie]), [
        _movie,
      ], reason: design);
    }
  });

  test('#397 AC-14: with no table or no links, every doc is missing', () {
    expect(docsMissingFromFilesTable('# Design\n$_movieRow', _paths), _paths);
    expect(
      docsMissingFromFilesTable(_filesSection(['| File | Covers |']), _paths),
      _paths,
    );
    expect(docsMissingFromFilesTable(_filesSection([]), []), isEmpty);
  });

  test('#397 AC-15: only a link to the exact file counts', () {
    List<String> missingWith(String row) =>
        docsMissingFromFilesTable(_filesSection([row]), [_movie]);

    expect(missingWith('| design/screens/movie.md | Movie |'), [_movie]);
    expect(missingWith('| [movies](design/screens/movies.md) | List |'), [
      _movie,
    ]);
    expect(
      missingWith('| [movie](design/screens/movie.md#top) | A |'),
      isEmpty,
    );
  });

  test('#397 AC-16: linkTargets returns every target in order', () {
    expect(linkTargets('[b](b.md) and [a](a.md#top)\n[c](c.md)'), [
      'b.md',
      'a.md#top',
      'c.md',
    ]);
    expect(linkTargets('No links [here] (at all).'), isEmpty);
  });

  test('#397 AC-17: designDocEntry returns one bullet and its lines', () {
    final entry = designDocEntry(_components, '`RaisedSurface`');

    expect(entry, startsWith('- `RaisedSurface`'));
    expect(entry, endsWith('No blur and no border.'));
    expect(entry, isNot(contains('- `AppCard`')));
    expect(
      () => designDocEntry(_components, '`NoSuchWidget`'),
      throwsA(isA<TestFailure>()),
    );
  });

  test('#397 AC-18: readDesignDocs covers every design doc', () {
    expectAll(readDesignDocs(), [
      '# Design\n',
      '# Shared components\n',
      '# Ready\n',
    ]);
  });
}
