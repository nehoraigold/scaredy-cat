import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _commentLine = RegExp(r'^\s*(//|\*|/\*).*$', multiLine: true);
final _stringLiteral = RegExp(
  r"'([^'\n]*)'"
  '|'
  r'"([^"\n]*)"',
);

/// An API version path (`v1/movies`) or a bare version (`v1`).
final _version = RegExp(r'(^|[^\w.])v\d+/|^v\d+$');

bool _namesAVersion(String source) => _stringLiteral
    .allMatches(source.replaceAll(_commentLine, ''))
    .any((match) => _version.hasMatch(match.group(1) ?? match.group(2)!));

List<File> _dartFilesUnder(String folder) => [
  for (final entity in Directory(folder).listSync(recursive: true))
    if (entity is File && entity.path.endsWith('.dart')) entity,
];

bool _isInDataLayer(File file) =>
    file.uri.pathSegments.join('/').startsWith('lib/data/');

List<String> _filesNamingAVersion(Iterable<File> files) => [
  for (final file in files)
    if (_namesAVersion(file.readAsStringSync())) file.path,
];

void main() {
  test('AC-3a, AC-3c: nothing outside lib/data/ names the API version', () {
    final outsideData = _dartFilesUnder('lib').where((f) => !_isInDataLayer(f));

    expect(outsideData, isNotEmpty);
    expect(_filesNamingAVersion(outsideData), isEmpty);
  });

  test('AC-3b: the scan reports a file that names a version', () {
    final dir = Directory.systemTemp.createTempSync('api_version_guard');
    addTearDown(() => dir.deleteSync(recursive: true));
    final pathFile = File('${dir.path}/path.dart')
      ..writeAsStringSync("const p = 'v1/movies';");
    final bareFile = File('${dir.path}/bare.dart')
      ..writeAsStringSync('const v = "v2";');
    final cleanFile = File('${dir.path}/clean.dart')
      ..writeAsStringSync("// Don't add 'v1/' here.\nconst a = 'video/v1x';");

    expect(_filesNamingAVersion([pathFile, bareFile, cleanFile]), [
      pathFile.path,
      bareFile.path,
    ]);
  });

  test('AC-3d: the old decoder name is gone everywhere', () {
    // Split so this file doesn't match itself.
    const oldNames = [
      'movie_payload'
          '_decoder',
      'MoviePayload'
          'Decoder',
    ];
    final hits = [
      for (final folder in ['lib', 'test', 'tool'])
        for (final file in _dartFilesUnder(folder))
          if (oldNames.any(file.readAsStringSync().contains)) file.path,
    ];

    expect(hits, isEmpty);
  });
}
