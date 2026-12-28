import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _source = 'docs/design/logo';
const _versions = ['', '_fur', '_fur_chin'];
final _viewBox = RegExp('viewBox="([^"]*)"');
final _hexColor = RegExp('#[0-9a-fA-F]{6}\\b');

String _svg(String expression, String version) =>
    File('$_source/scaredycat_$expression$version.svg').readAsStringSync();

Set<String> _colors(String svg) => {
  for (final match in _hexColor.allMatches(svg)) match[0]!.toLowerCase(),
};

void main() {
  test('#261 AC-1: docs/design/logo/ has all three happy versions', () {
    for (final version in _versions) {
      expect(
        File('$_source/scaredycat_happy$version.svg').existsSync(),
        isTrue,
        reason: 'scaredycat_happy$version.svg is missing',
      );
    }
    final draftNames = Directory(_source)
        .listSync()
        .map((entry) => entry.uri.pathSegments.last)
        .where((name) => name.contains('_v5'));
    expect(draftNames, isEmpty);
  });

  test('#261 AC-2: each happy version keeps its normal viewBox and colors', () {
    for (final version in _versions) {
      final happy = _svg('happy', version);
      final normal = _svg('normal', version);

      expect(
        _viewBox.firstMatch(happy)?[1],
        _viewBox.firstMatch(normal)?[1],
        reason: 'viewBox of happy$version',
      );
      expect(
        _colors(normal),
        containsAll(_colors(happy)),
        reason: 'colors of happy$version',
      );
    }
  });
}
