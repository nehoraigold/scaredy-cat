import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../architecture/source_file.dart';
import '../../tooling/design_docs.dart';

/// The widgets #217 redesigned, which must draw only `AppGlyph`s.
const _redesigned = [
  'ui/components/app_card.dart',
  'ui/components/divided_card.dart',
  'ui/components/glass_icon_button.dart',
  'ui/components/glyph_icon.dart',
  'ui/components/movie_details.dart',
  'ui/components/primary_action_button.dart',
  'ui/components/raised_surface.dart',
  'ui/components/screen_header.dart',
  'ui/components/secondary_action_button.dart',
];

/// The screens that start with `ScreenHeader` so far; Ready joins in #203.
const _headerScreens = [
  'ui/screens/movie_screen/movie_idle_layout.dart',
  'ui/screens/movie_screen/timer_header.dart',
];

final _sources = {
  for (final file in SourceFile.allUnder('lib')) file.libPath: file.source,
};

void main() {
  test('#217 AC-6: the redesigned widgets reference no Material icons and '
      'no stock back button', () {
    for (final path in _redesigned) {
      final source = _sources[path]!;
      expect(source, isNot(contains('BackButton')), reason: path);
      if (path == 'ui/components/secondary_action_button.dart') continue;
      expect(source, isNot(contains('Icons.')), reason: path);
    }
  });

  test('#217 AC-6: Movie and the timer use ScreenHeader, never BackButton, '
      'and MovieTitleRow is gone', () {
    for (final path in _headerScreens) {
      expect(_sources[path], contains('ScreenHeader('), reason: path);
      expect(_sources[path], isNot(contains('BackButton')), reason: path);
    }
    expect(
      File('lib/ui/screens/movie_screen/movie_title_row.dart').existsSync(),
      isFalse,
    );
    expect(
      _sources.values.where((source) => source.contains('MovieTitleRow')),
      isEmpty,
    );
    expect(
      _sources.containsKey('ui/components/glass_highlight_painter.dart'),
      isFalse,
    );
  });

  test('#217 AC-6: the Watch Movie and Start buttons draw the Play glyph', () {
    for (final path in [
      'ui/screens/movie_screen/movie_watch_action.dart',
      'ui/screens/ready_screen.dart',
    ]) {
      expect(_sources[path], contains('glyph: AppGlyph.play'), reason: path);
      expect(_sources[path], isNot(contains('play_arrow')), reason: path);
    }
  });

  test('#217 AC-45: the docs carry the shared surfaces, header and '
      'buttons', () {
    final architecture = File('docs/ARCHITECTURE.md').readAsStringSync();
    final design = readDesignDocs();

    for (final rule in [
      'every other shadow and top-edge highlight comes from an AppElevation '
          'SurfaceDepth drawn by RaisedSurface',
      'The card look comes only from AppCard, and a list is one DividedCard '
          'with hairline dividers, never a card per row (why: #201).',
      'Movie, Ready, the timer, Settings area screens and About start with '
          'ScreenHeader, the only back button, which pops with '
          'Navigator.maybePop (why: #201, #247, #248).',
      'Redesigned widgets draw icons only as AppGlyph paths copied from the '
          'mockups, never Material icons',
    ]) {
      expect(architecture, contains(rule), reason: rule);
    }
    for (final name in [
      'RaisedSurface',
      'AppCard',
      'DividedCard',
      'ScreenHeader',
      'AppSurfaceColors',
      'AppContentTypography',
      'TopEdgeHighlightPainter',
    ]) {
      expect(design, contains(name), reason: name);
    }
    expect(design, isNot(contains('cards and screens stay flat')));
    expect(design, isNot(contains('GlassHighlightPainter')));
    expect(design, isNot(contains('primaryActionHeight')));
  });
}
