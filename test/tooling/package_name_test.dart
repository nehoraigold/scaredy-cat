import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_imports_file.dart';
import '../architecture/layer.dart';

const _package = 'scaredy_cat';

// Built from parts so the repo-wide scan for old names (AC-11) skips this file.
const _oldPackage =
    'jump_scare'
    '_app';
const _oldImport = 'package:$_oldPackage';
const _oldClass =
    'Jump'
    'ScareApp';

Iterable<File> _dartFilesUnder(String directory) =>
    Directory(directory)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

String _pubspecName() => RegExp(
  r'^name:\s*(\S+)',
  multiLine: true,
).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;

void main() {
  test('AC-6: pubspec, layer checks and coverage tooling say scaredy_cat', () {
    expect(_pubspecName(), _package);
    expect(Layer.package, _package);
    expect(CoverageImportsFile.packageName, _package);
  });

  test('AC-7: no Dart file imports the old package name', () {
    final offenders = ['lib', 'test', 'tool']
        .expand(_dartFilesUnder)
        .where((file) => file.readAsStringSync().contains(_oldImport))
        .map((file) => file.path);

    expect(offenders, isEmpty);
  });

  test('AC-7: ScaredyCatApp replaces the old app class and file', () {
    expect(
      File('lib/composition_root/$_oldPackage.dart').existsSync(),
      isFalse,
    );
    final source = File('lib/composition_root/scaredy_cat_app.dart')
        .readAsStringSync();
    expect(source, contains('class ScaredyCatApp '));
    expect(source, isNot(contains(_oldClass)));
  });
}
