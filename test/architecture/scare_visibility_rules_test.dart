import 'package:flutter_test/flutter_test.dart';

import 'source_file.dart';

final _lib = SourceFile.allUnder('lib');

void main() {
  test(
    'AC-40: the controller and every alert ignore the visibility policy',
    () {
      final alertFiles = _lib.where(
        (file) =>
            file.libPath == 'application/playback_controller.dart' ||
            file.source.contains('implements JumpScareAlert'),
      );

      expect(alertFiles.length, greaterThanOrEqualTo(2));
      for (final file in alertFiles) {
        expect(
          file.source,
          isNot(contains('scare_visibility')),
          reason: file.libPath,
        );
      }
    },
  );

  test('AC-41: only the preset, its holder and the Settings row know about '
      'spoiler-free', () {
    final users = [
      for (final file in _lib)
        if (file.source.contains('isSpoilerFree')) file.libPath,
    ];

    expect(users..sort(), [
      'application/scare_visibility_settings.dart',
      'domain/scare_visibility_policy.dart',
      'ui/settings/spoiler_free_setting_row.dart',
    ]);
  });
}
