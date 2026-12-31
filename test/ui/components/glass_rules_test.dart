import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../../architecture/source_file.dart';
import '../../tooling/design_docs.dart';

const _glassFile = 'ui/components/glass/glass_surface.dart';
final _blur = RegExp(r'BackdropFilter|ImageFilter\.blur');
final _shadow = RegExp(r'AppElevation\.glass\b');

final _sources = SourceFile.allUnder('lib');

List<String> _filesMatching(RegExp pattern) => [
  for (final file in _sources)
    if (pattern.hasMatch(file.source)) file.libPath,
];

void main() {
  test('AC-34: only GlassSurface blurs or casts the glass shadow', () {
    expect(_filesMatching(_blur), [_glassFile]);
    expect(_filesMatching(_shadow), [_glassFile]);
  });

  test('AC-34: Material shadows stay off', () {
    expect(AppTheme.build().colorScheme.shadow.a, 0);
  });

  test('AC-35: the docs describe the glass bars', () {
    final design = readDesignDocs();
    final architecture = File('docs/ARCHITECTURE.md').readAsStringSync();

    for (final name in ['GlassSurface', 'MovieSearchDock', 'TabDock']) {
      expect(design, contains(name), reason: name);
    }
    for (final rule in [
      'Glass and its shadow are drawn only by GlassSurface',
      'Movie search state lives only in MovieSearch',
      'Tab screens and pushed screens with no tab bar scroll behind a '
          'floating',
      'MovieSearchDock, MovieSearchButton',
    ]) {
      expect(architecture, contains(rule), reason: rule);
    }
  });
}
