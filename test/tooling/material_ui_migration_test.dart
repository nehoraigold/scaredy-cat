import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _sdkMaterial = 'package:flutter/material.dart';
const _materialUi = 'package:material_ui/material_ui.dart';

List<File> _dartFiles() => [
  for (final dir in ['lib', 'test'])
    ...Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart')),
];

Iterable<String> _importLines(File file) => file
    .readAsLinesSync()
    .map((line) => line.trim())
    .where((line) => line.startsWith('import '));

bool _importsSdkMaterial(File file) =>
    _importLines(file).any((line) => line.contains(_sdkMaterial));

void main() {
  test('AC-1: no file imports package:flutter/material.dart', () {
    final offenders = _dartFiles().where(_importsSdkMaterial);

    expect(offenders.map((file) => file.path), isEmpty);
  });

  test('AC-2: no deprecation suppressions remain', () {
    // Split so that this file does not match its own search.
    const suppression =
        'deprecated_'
        'member_use';
    final offenders = _dartFiles().where(
      (file) => file.readAsStringSync().contains(suppression),
    );

    expect(offenders.map((file) => file.path), isEmpty);
  });

  test(
    'AC-4: pubspec.yaml depends on material_ui and keeps Material icons',
    () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(pubspec, contains('material_ui: ^1.14.0'));
      expect(pubspec, contains('uses-material-design: true'));
    },
  );

  // #5 replaced app_state.dart with these two state holders.
  for (final path in [
    'lib/application/movies/movie_selection.dart',
    'lib/application/playback/playback_controller.dart',
  ]) {
    test('AC-5: $path imports no Material library', () {
      final imports = _importLines(File(path)).toList();

      expect(imports, contains("import 'package:flutter/foundation.dart';"));
      expect(imports.where((line) => line.contains('material')), isEmpty);
    });
  }

  test('AC-6: material_ui imports use single quotes', () {
    final doubleQuoted = _dartFiles().where(
      (file) => _importLines(file).contains('import "$_materialUi";'),
    );

    expect(doubleQuoted.map((file) => file.path), isEmpty);
  });
}
