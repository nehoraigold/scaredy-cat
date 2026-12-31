import 'package:flutter_test/flutter_test.dart';

import '../../architecture/source_file.dart';
import '../../tooling/design_docs.dart';

/// The widgets #218 redesigned, which must draw only `AppGlyph`s.
const _redesigned = [
  'ui/components/app_header.dart',
  'ui/components/card_row_ink.dart',
  'ui/components/movie_list_loading_view.dart',
  'ui/components/movie_load_error_view.dart',
  'ui/components/movie_row.dart',
  'ui/components/status_view.dart',
  'ui/screens/movies_screen.dart',
];

final _sources = {
  for (final file in SourceFile.allUnder('lib')) file.libPath: file.source,
};

void main() {
  test('AC-6: the Movies widgets use no Material icons or ListTile, and '
      'MovieCard is gone', () {
    for (final path in _redesigned) {
      final source = _sources[path]!;
      expect(source, isNot(contains('Icons.')), reason: path);
      expect(source, isNot(contains('ListTile')), reason: path);
    }
    expect(_sources.containsKey('ui/components/movie_card.dart'), isFalse);
    expect(
      _sources.values.where((source) => source.contains('MovieCard')),
      isEmpty,
    );
  });

  test('AC-7: the row draws the rowChevron glyph', () {
    expect(_sources['ui/components/movie_row.dart'], contains('rowChevron'));
  });

  test('AC-2: Movies is one lazy DividedSliverCard of rows, never a card '
      'per row (#326)', () {
    final screen = _sources['ui/screens/movies_screen.dart']!;
    expect(screen, contains('DividedSliverCard('));
    expect(screen, isNot(contains('DividedCard(')));
    expect(screen, isNot(contains('AppCard(')));
  });

  test('AC-45: DESIGN.md describes the Movies rows and status views', () {
    final design = readDesignDocs();

    for (final name in [
      'MovieRow',
      'CardRowInk',
      'rowChevron',
      'logoStatus',
      'AppNoMoviesLayout.top',
    ]) {
      expect(design, contains(name), reason: name);
    }
    expect(design, isNot(contains('MovieCard')));
  });
}
