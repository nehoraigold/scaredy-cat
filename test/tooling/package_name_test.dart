import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_imports_file.dart';
import '../architecture/layer.dart';

const _package = 'scaredy_cat';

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
}
