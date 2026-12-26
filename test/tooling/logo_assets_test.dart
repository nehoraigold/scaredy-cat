import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';

import '../architecture/source_file.dart';

const _bundled = 'assets/logo';
const _source = 'docs/design/logo';
const _component = 'ui/components/scaredy_cat_logo.dart';
const _names = 'ui/components/logo_expression.dart';
const _fur = '_fur';

/// Flashing or glowing effects a dark theater must never see behind the cat.
final _brightEffects = RegExp(
  'AnimatedOpacity|FadeTransition|BoxShadow|Shadow\\(|blurRadius|'
  'Colors\\.white',
);

List<String> _fileNames(String folder) =>
    Directory(folder)
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .toList()
      ..sort();

void main() {
  test('#159 AC-9, #169 AC-5: assets/logo/ bundles exactly the 4 no-fur '
      'SVGs', () {
    final expected = [
      for (final expression in LogoExpression.values)
        expression.assetPath.split('/').last,
    ]..sort();

    expect(_fileNames(_bundled), expected);
    for (final name in expected) {
      expect(
        File('$_bundled/$name').readAsBytesSync(),
        File('$_source/$name').readAsBytesSync(),
        reason: '$name differs from its copy in $_source',
      );
    }
    expect(File('pubspec.yaml').readAsStringSync(), contains('- $_bundled/'));
    expect(_fileNames(_bundled).where((name) => name.contains(_fur)), isEmpty);
  });

  test('#169 AC-6: neither lib/ nor pubspec.yaml names a fur version', () {
    final naming = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.source.contains(_fur)) file.libPath,
    ];

    expect(naming, isEmpty);
    expect(File('pubspec.yaml').readAsStringSync(), isNot(contains(_fur)));
  });

  test('#159 AC-10: only ScaredyCatLogo imports flutter_svg', () {
    final importers = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.source.contains('package:flutter_svg/')) file.libPath,
    ];

    expect(importers, [_component]);
  });

  test('#159 AC-10: only LogoExpression names a logo asset', () {
    final naming = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.source.contains('assets/logo') ||
            file.source.contains('scaredycat_'))
          file.libPath,
    ];

    expect(naming, [_names]);
  });

  test('#159 AC-14: nothing that shows the cat flashes, glows or fades', () {
    final showingCat = SourceFile.allUnder('lib')
        .where((file) => file.source.contains('ScaredyCatLogo'));

    expect(showingCat, isNotEmpty);
    for (final file in showingCat) {
      expect(
        _brightEffects.hasMatch(file.source),
        isFalse,
        reason: file.libPath,
      );
    }
  });

  test('#159 E-10: pubspec.lock resolves flutter_svg', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('flutter_svg:'));
    expect(
      File('pubspec.lock').readAsStringSync(),
      contains(RegExp(r'^  flutter_svg:$', multiLine: true)),
    );
  });

  test('#159 E-11: the throwaway icon source test is never committed', () {
    expect(
      File('test/ui/golden/app_icon_source_test.dart').existsSync(),
      false,
    );
  });
}
