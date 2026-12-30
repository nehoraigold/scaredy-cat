import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'markdown_links.dart';

/// The design system as one text: `docs/DESIGN.md` and the files it links to.
String readDesignDocs() => [
  'docs/DESIGN.md',
  ...designDocPaths(),
].map((path) => File(path).readAsStringSync()).join('\n');

/// `docs/design/components.md` and every `.md` file under
/// `docs/design/screens/`, sorted.
List<String> designDocPaths() => [
  'docs/design/components.md',
  ...Directory('docs/design/screens')
      .listSync()
      .whereType<File>()
      .map((file) => file.path)
      .where((path) => path.endsWith('.md')),
]..sort();

/// The [docPaths] with no link in a row of [design]'s "Files" table.
List<String> docsMissingFromFilesTable(
  String design,
  Iterable<String> docPaths,
) {
  final linked = linkTargets(_filesTable(design))
      .map((target) => 'docs/${target.split('#').first}')
      .toSet();
  return docPaths.where((path) => !linked.contains(path)).toList();
}

// Only the rows count, because the prose around the table links files too.
String _filesTable(String design) => design
    .split('\n')
    .skipWhile((line) => line != '## Files')
    .skip(1)
    .takeWhile((line) => !line.startsWith('## '))
    .where((line) => line.startsWith('|'))
    .join('\n');

/// The bullet that starts with [name] in [path], with its indented lines.
String designDocEntry(String path, String name) {
  final lines = File(path).readAsLinesSync();
  final start = lines.indexWhere(
    (line) => line.trimLeft().startsWith('- $name'),
  );
  expect(start, isNonNegative, reason: '$path has no "$name" entry');
  final indent = ' ' * (lines[start].indexOf('-') + 1);
  final rest = lines
      .skip(start + 1)
      .takeWhile((line) => line.startsWith(indent));
  return [lines[start], ...rest].join('\n');
}
