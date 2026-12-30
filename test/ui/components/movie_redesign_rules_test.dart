import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../architecture/source_file.dart';
import '../../tooling/design_docs.dart';

/// The widgets #201 redesigned, which must draw only `AppGlyph`s and use no
/// stock Material navigation or expansion widgets.
const _redesigned = [
  'ui/app_shell.dart',
  'ui/components/bottom_fade.dart',
  'ui/components/jump_scare_tile.dart',
  'ui/components/jump_scare_type_style.dart',
  'ui/components/now_playing_bar.dart',
  'ui/components/now_playing_toggle.dart',
  'ui/components/scare_summary.dart',
  'ui/components/switch_movie_sheet.dart',
  'ui/navigation/floating_bottom_bar.dart',
  'ui/navigation/now_playing_slot.dart',
  'ui/screens/movie_screen.dart',
  'ui/screens/movie_screen/movie_idle_layout.dart',
];

const _stockWidgets = ['BackButton', 'ExpansionTile', 'NavigationBar('];

final _sources = {
  for (final file in SourceFile.allUnder('lib')) file.libPath: file.source,
};

void main() {
  test('AC-6: the Movie widgets use no Material icons, BackButton, '
      'ExpansionTile or NavigationBar', () {
    for (final path in _redesigned) {
      final source = _sources[path]!;
      expect(source, isNot(contains('Icons.')), reason: path);
      for (final widget in _stockWidgets) {
        expect(source, isNot(contains(widget)), reason: '$path: $widget');
      }
    }
  });

  test('AC-6: no file under lib/ui uses ExpansionTile, and MovieTitleRow '
      'and MovieCard are gone', () {
    final ui = _sources.entries.where((entry) => entry.key.startsWith('ui/'));
    for (final MapEntry(key: path, value: source) in ui) {
      expect(source, isNot(contains('ExpansionTile')), reason: path);
      expect(source, isNot(contains('MovieTitleRow')), reason: path);
      expect(source, isNot(contains('MovieCard')), reason: path);
    }
  });

  test('AC-6: the shell builds BottomFade and FloatingBottomBar', () {
    final shell = _sources['ui/app_shell.dart'];
    expect(shell, contains('BottomFade()'));
    expect(shell, contains('FloatingBottomBar('));
  });

  test('AC-1 (#298): the idle Movie screen is built by '
      'NowPlayingScreenFrame', () {
    final movie = _sources['ui/screens/movie_screen.dart'];
    expect(movie, contains('NowPlayingScreenFrame.scrollAwareFade('));
    for (final chrome in [
      'FloatingBottomBar(',
      'NowPlayingSlot(',
      'BottomFade(',
      'ScrollAwareBottomFade(',
    ]) {
      expect(movie, isNot(contains(chrome)), reason: chrome);
    }
  });

  test('AC-45: DESIGN.md and ARCHITECTURE.md describe Movie and the '
      'sheet', () {
    final design = readDesignDocs();
    final architecture = File('docs/ARCHITECTURE.md').readAsStringSync();

    for (final name in [
      'scareWarning',
      'JumpScareTile',
      'ScareSummary',
      'SwitchMovieSheet',
      'AppElevation.sheet',
      'scrim',
    ]) {
      expect(design, contains(name), reason: name);
    }
    expect(
      architecture,
      contains(
        'Tab screens and pushed screens with no tab bar scroll behind a '
        'floating bottom bar placed by FloatingBottomBar under BottomFade',
      ),
    );
  });
}
