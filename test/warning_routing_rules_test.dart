import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, String> _libSources() => {
  for (final file
      in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart')))
    file.path.replaceAll(r'\', '/'): file.readAsStringSync(),
};

final _warningTerms = RegExp('BackgroundWarning|WarningDestination|Routing');

void main() {
  final sources = _libSources();

  test('AC-12 (#355): only StartupInputs reads the running platform', () {
    final readers = sources.entries
        .where(
          (entry) =>
              entry.value.contains('defaultTargetPlatform') ||
              entry.value.contains('kIsWeb'),
        )
        .map((entry) => entry.key);

    expect(readers, ['lib/composition_root/startup_inputs.dart']);
  });

  test('AC-12 (#355): only the factory checks the platform for background '
      'warnings, and only to feed WarningRouting', () {
    final checkers = sources.entries
        .where(
          (entry) =>
              // A check names a platform; SettingsPlatform only carries the
              // type beside the decided destination (#356).
              entry.value.contains('TargetPlatform.') &&
              _warningTerms.hasMatch(entry.value),
        )
        .map((entry) => entry.key);

    expect(checkers, ['lib/composition_root/background_warnings_factory.dart']);
    expect(
      sources['lib/composition_root/background_warnings_factory.dart'],
      contains('WarningRouting.destination('),
    );
  });
}
