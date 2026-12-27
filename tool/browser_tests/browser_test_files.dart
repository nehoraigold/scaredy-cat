import 'dart:io';

// Anchored at column 0 so a commented-out or indented `@TestOn` doesn't count.
final _testOnAnnotation = RegExp(
  r'''^@TestOn\((['"])(.*?)\1\)''',
  multiLine: true,
);
final _browserPlatform = RegExp(r'(?<!!\s*)\bbrowser\b');

/// Paths of every `.dart` file under [testRoot] whose top-level `@TestOn`
/// selector names `browser`, sorted and `/`-separated.
///
/// Each path starts with [testRoot]'s own path, so a relative root gives paths
/// that `flutter test` accepts from the same working directory.
///
/// Throws a [StateError] naming [testRoot] rather than returning an empty list,
/// so a renamed annotation or a bad scan can't make CI pass on no tests.
List<String> browserTestFiles(Directory testRoot) {
  final files =
      testRoot
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => _selectsBrowser(file.readAsStringSync()))
          .map((file) => file.path.replaceAll(r'\', '/'))
          .toList()
        ..sort();
  if (files.isEmpty) {
    throw StateError('No @TestOn browser test found in ${testRoot.path}');
  }
  return files;
}

bool _selectsBrowser(String source) => _testOnAnnotation
    .allMatches(source)
    .any((match) => _browserPlatform.hasMatch(match.group(2)!));
