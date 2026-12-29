import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import 'architecture/animated_size_check.dart';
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

  test('#243 AC-11: only ReducibleAnimatedSize builds an AnimatedSize', () {
    final problems = const AnimatedSizeCheck().problemsIn(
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

  test('#199 AC-12, #245 AC-1: the pubspec bundles the display family as '
      'one variable file with no weight', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(_declaredFamilies(pubspec), [AppTypography.displayFamily]);
    expect(_matches(pubspec, r'^\s+weight:\s*(\d+)'), isEmpty);
    final assets = _matches(pubspec, r'^\s+- asset:\s*(\S+)');
    expect(assets, ['$_fontFolder/BricolageGrotesque-Variable.ttf']);
    expect(File(assets.single).existsSync(), isTrue);
    for (final removed in ['SemiBold', 'Bold']) {
      final path = '$_fontFolder/BricolageGrotesque-$removed.ttf';
      expect(File(path).existsSync(), isFalse, reason: path);
    }
  });

  test('#245 AC-15: no display style gets a new fontSize through copyWith', () {
    final problems = [
      for (final file in SourceFile.allUnder('lib'))
        for (final match in _displayFontSizeCopy.allMatches(file.source))
          '${file.libPath}: ${match.group(0)}',
    ];

    expect(problems, isEmpty, reason: problems.join('\n'));
    for (final stale in [
      'AppTypography.countdown.copyWith(fontSize: 76)',
      'theme.textTheme.titleMedium!.copyWith(color: c, fontSize: 20)',
    ]) {
      expect(_displayFontSizeCopy.hasMatch(stale), isTrue, reason: stale);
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

/// A `copyWith` that sets `fontSize` on an `AppTypography` style or a
/// display slot of a text theme, which would leave its `opsz` stale.
final _displayFontSizeCopy = RegExp(
  r'(AppTypography\.\w+|textTheme\.(displaySmall|headlineLarge|headlineSmall|'
  r'titleMedium)!?)\s*\.copyWith\([^;]*?fontSize:',
);

List<String> _declaredFamilies(String pubspec) =>
    _matches(pubspec, r'^\s+- family:\s*(\S+)');

List<String> _matches(String source, String pattern) => [
  for (final match in RegExp(pattern, multiLine: true).allMatches(source))
    match.group(1)!,
];
