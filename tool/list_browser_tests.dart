import 'dart:io';

import 'browser_tests/browser_test_files.dart';

const _defaultTestRoot = 'test';

/// Prints every browser test under `test/` (or the folder given as the only
/// argument) on one line, for CI to pass to `flutter test --platform chrome`.
void main(List<String> arguments) {
  final root = arguments.isEmpty ? _defaultTestRoot : arguments.first;
  try {
    stdout.writeln(browserTestFiles(Directory(root)).join(' '));
  } on StateError catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}
