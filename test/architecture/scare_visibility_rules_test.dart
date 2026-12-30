import 'package:flutter_test/flutter_test.dart';

import 'source_file.dart';
import 'temp_project.dart';

const _setting = 'SpoilerFreePreference';

/// The only code that may know the setting; the rest reads ScareVisibility.
const _allowedFiles = {
  'application/spoiler_free_preference.dart',
  'app/settings_providers.dart',
};
const _allowedFolder = 'ui/settings/';

/// Every other file under [libRoot] that names the setting.
List<String> _offendersIn(String libRoot) => [
  for (final file in SourceFile.allUnder(libRoot))
    if (!_allowedFiles.contains(file.libPath) &&
        !file.libPath.startsWith(_allowedFolder) &&
        file.source.contains(_setting))
      file.libPath,
];

void main() {
  test('#422 AC-30: only the settings wiring and rows know Spoiler-free', () {
    expect(_offendersIn('lib'), isEmpty);
  });

  test('#422 AC-30: every allowed place really names the setting', () {
    final naming = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.source.contains(_setting)) file.libPath,
    ];

    expect(naming, containsAll(_allowedFiles));
    expect(naming, contains(startsWith(_allowedFolder)));
  });

  test('#422 AC-30: any other file that names it fails', () {
    final project = TempProject();
    addTearDown(project.delete);
    const source = 'context.watch<$_setting>();';
    project
      ..write('lib/app/settings_providers.dart', source)
      ..write('lib/ui/settings/spoiler_free_row.dart', source)
      ..write('lib/ui/screens/movie_screen.dart', source)
      ..write('lib/ui/components/jump_scare_tile.dart', source);

    expect(
      _offendersIn(project.libRoot),
      unorderedEquals([
        'ui/screens/movie_screen.dart',
        'ui/components/jump_scare_tile.dart',
      ]),
    );
  });
}
