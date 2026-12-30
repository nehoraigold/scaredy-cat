import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'markdown_links.dart';

const _docs = [
  'docs/PRODUCT.md',
  'docs/DESIGN.md',
  'docs/ARCHITECTURE.md',
  'docs/TESTING.md',
  'docs/WORKFLOW.md',
];

String _read(String path) => File(path).readAsStringSync();

String _readme() => _read('README.md');

Iterable<String> _commandLines(String markdown) => markdown
    .split('\n')
    .where((line) => line.startsWith('flutter ') || line.startsWith('dart '));

String _pinnedVersion() =>
    RegExp(r'flutter-version:\s*(\S+)')
        .firstMatch(_read('.github/actions/setup-flutter/action.yml'))!
        .group(1)!;

void main() {
  test('AC-1: the Flutter template text is gone', () {
    final readme = _readme();

    expect(readme, isNot(contains('A new Flutter project')));
    expect(readme, isNot(contains('starting point for a Flutter application')));
    expect(readme, isNot(contains('docs.flutter.dev')));
  });

  test(
    'AC-3: every command line matches CLAUDE.md character for character',
    () {
      final claudeLines = _read('CLAUDE.md').split('\n').toSet();
      final commands = _commandLines(_readme()).toList();

      expect(commands, contains(startsWith('flutter pub get')));
      expect(
        commands,
        contains(contains('--dart-define=BACKEND_URL=https://')),
      );
      expect(commands.where((line) => !claudeLines.contains(line)), isEmpty);
    },
  );

  test('AC-4: names the pin file, not the pinned version', () {
    final readme = _readme();

    expect(readme, contains('.github/actions/setup-flutter/action.yml'));
    expect(readme, contains('docs/TESTING.md'));
    expect(readme, isNot(contains(_pinnedVersion())));
  });

  test('AC-5: lists the format, analyze and test commands only', () {
    final readme = _readme();

    for (final command in [
      'dart format lib test tool',
      'flutter analyze',
      'flutter test ',
      'flutter test --coverage',
    ]) {
      expect(readme, contains(command));
    }
    expect(readme, isNot(contains('--update-goldens')));
  });

  test('AC-6: links to every doc', () {
    final targets = linkTargets(_readme()).toSet();

    expect(targets, containsAll(_docs));
  });

  test('AC-7: every relative link resolves to a file', () {
    final missing = linkTargets(_readme())
        .map((target) => target.split('#').first)
        .where((path) => !File(path).existsSync());

    expect(missing, isEmpty);
  });

  test('E-2, E-3: no absolute links and no real backend host', () {
    final readme = _readme();

    expect(linkTargets(readme).where((t) => t.contains('://')), isEmpty);
    expect(RegExp(r'https://(?!<host>/)').hasMatch(readme), isFalse);
  });
}
