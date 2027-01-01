import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'design_docs.dart';

const _design = 'docs/DESIGN.md';
const _navigation = 'docs/design/screens/navigation.md';

const _tokenClasses = [
  'AppSpacing',
  'AppRadius',
  'AppSizes',
  'AppColors',
  'AppColorScheme',
  'AppGlassColors',
  'AppSurfaceColors',
  'AppTimerColors',
  'AppGradients',
  'AppElevation',
  'AppTypography',
  'AppContentTypography',
  'AppGlassTypography',
  'AppMotion',
];

const _logoSizes = ['logoMark', 'logoStatus', 'logoHero'];

List<String> _tokensSection() =>
    File(_design)
        .readAsLinesSync()
        .skipWhile((line) => line != '## Tokens')
        .skip(1)
        .takeWhile((line) => !line.startsWith('## '))
        .toList();

void main() {
  test('#396 AC-1: each token class has one line of its own', () {
    final lines = _tokensSection();

    expect(lines.where((line) => line.startsWith('|')), isEmpty);
    for (final name in _tokenClasses) {
      expect(
        lines.where((line) => line.startsWith('- `$name`:')),
        hasLength(1),
        reason: name,
      );
    }
  });

  test('#396 AC-2: the tab label rule is in the Tab bar entry only', () {
    const token = 'tabLabelMaxTextScale';

    expect(designDocEntry(_navigation, '**Tab bar**'), contains(token));
    expect(File(_design).readAsStringSync(), isNot(contains(token)));
  });

  test('#396 AC-6: logo sizes and backgrounds have separate lines', () {
    for (final line in File(_design).readAsLinesSync()) {
      expect(_logoSizes.where(line.contains).length, lessThan(2), reason: line);
      expect(
        line.contains('`background`') && line.contains('`timerBackground`'),
        isFalse,
        reason: line,
      );
    }
  });
}
