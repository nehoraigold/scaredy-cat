import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import 'architecture/design_token_check.dart';
import 'architecture/reduce_motion_check.dart';
import 'architecture/source_file.dart';

/// Names that went away with the E1234 timer panel (#105).
const _removedNames = [
  'E1234',
  'PlaybackComponent',
  'timerPanelMaxWidth',
  'countdownFontFamily',
];

void main() {
  test('AC-3: no widget under lib/ui/ hard-codes a design value', () {
    final problems = const DesignTokenCheck().problemsIn(
      SourceFile.allUnder('lib'),
    );

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('#227 AC-1: only AppMotion reads the reduce-motion flag', () {
    final problems = const ReduceMotionCheck().problemsIn(
      SourceFile.allUnder('lib'),
    );

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('#105 AC-26: nothing in lib/ or pubspec.yaml names the old panel', () {
    final sources = {
      for (final file in SourceFile.allUnder('lib'))
        'lib/${file.libPath}': file.source,
      'pubspec.yaml': File('pubspec.yaml').readAsStringSync(),
    };

    for (final MapEntry(key: path, value: source) in sources.entries) {
      for (final name in _removedNames) {
        expect(source, isNot(contains(name)), reason: '$path names $name');
      }
    }
  });

  test('#199 AC-12: the pubspec bundles the display family, 600 and 700', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(_declaredFamilies(pubspec), [AppTypography.displayFamily]);
    expect(_matches(pubspec, r'^\s+weight:\s*(\d+)'), ['600', '700']);
    final assets = _matches(pubspec, r'^\s+- asset:\s*(\S+)');
    expect(assets, hasLength(2));
    for (final asset in assets) {
      expect(asset, startsWith('$_fontFolder/'));
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });

  test('#199 AC-13: the font license ships next to the font', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(File('$_fontFolder/OFL.txt').existsSync(), isTrue);
    expect(pubspec, contains('- $_fontFolder/OFL.txt'));
    expect(Directory('assets/fonts').listSync().map((entry) => entry.path), [
      'assets/fonts/bricolage_grotesque',
    ]);
  });

  test('#199 AC-16: only AppTypography names a font family', () {
    final namers = [
      for (final file in SourceFile.allUnder('lib'))
        if (_familyName.hasMatch(file.source)) file.libPath,
    ];

    expect(namers, [_typographyFile]);
  });
}

const _fontFolder = 'assets/fonts/bricolage_grotesque';
const _typographyFile = 'ui/theme/app_typography.dart';

/// A font family string, or a family set from anything but a theme lookup.
final _familyName = RegExp(
  '${AppTypography.displayFamily}|fontFamily:\\s*[\'"A-Z]',
);

List<String> _declaredFamilies(String pubspec) =>
    _matches(pubspec, r'^\s+- family:\s*(\S+)');

List<String> _matches(String source, String pattern) => [
  for (final match in RegExp(pattern, multiLine: true).allMatches(source))
    match.group(1)!,
];
