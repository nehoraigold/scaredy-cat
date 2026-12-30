import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _design = 'docs/DESIGN.md';
const _components = 'docs/design/components.md';
const _navigation = 'docs/design/screens/navigation.md';
const _movies = 'docs/design/screens/movies.md';
const _settings = 'docs/design/screens/settings.md';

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

/// The bullet that starts with [name] in [path], with its indented lines.
String _entry(String path, String name) {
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

void _expectAll(String text, List<String> terms) {
  for (final term in terms) {
    expect(text, contains(term), reason: term);
  }
}

void _expectNone(String text, List<String> terms) {
  for (final term in terms) {
    expect(text, isNot(contains(term)), reason: term);
  }
}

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

    expect(_entry(_navigation, '**Tab bar**'), contains(token));
    expect(File(_design).readAsStringSync(), isNot(contains(token)));
  });

  test('#396 AC-3: each glyph rule is on the screen that draws it', () {
    _expectAll(_entry(_movies, '**Refresh**'), ['300°', 'arrowhead']);
    _expectAll(_entry(_settings, '**Developer**'), [
      'wrench',
      '45°',
      'top right',
    ]);
    expect(File(_settings).readAsStringSync(), contains('eyeOff'));
  });

  test('#396 AC-4: the GlyphIcon entry keeps only shared rules', () {
    final entry = _entry(_components, '`GlyphIcon`');

    _expectAll(entry, [
      'never Material icons',
      'filled',
      'stroked',
      'round caps',
      "a tab's glyph doesn't change when it is selected",
    ]);
    _expectNone(entry, [
      'wrench',
      'eyeOff',
      'refresh',
      'checkCircle',
      'rowChevron',
    ]);
  });

  test('#396 AC-5: the shared token rules are in the Tokens section', () {
    final lines = _tokensSection();

    _expectAll(lines.join('\n'), [
      '48 dp',
      'AppMotion.duration',
      'Duration.zero',
      'slideOffset',
      'AppElevation.glass',
      'GlassSurface',
      'RaisedSurface',
      'ScreenBackground',
      '1.43',
      'AppTypography.sectionHeading',
    ]);
    expect(
      lines.where(
        (line) => line.contains('`error`') && line.contains('real warning'),
      ),
      isNotEmpty,
    );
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
