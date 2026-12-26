import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _actionPath = '.github/actions/setup-flutter/action.yml';
const _sharedSetup = 'uses: ./.github/actions/setup-flutter';
const _flutterWorkflows = [
  '.github/workflows/ci.yml',
  '.github/workflows/agent.yml',
  '.github/workflows/ios-build.yml',
];

String _read(String path) => File(path).readAsStringSync();

List<File> _yamlFilesUnder(String directory) =>
    Directory(directory)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.yml'))
        .toList();

String _pinnedVersion() {
  final match = RegExp(r'flutter-version:\s*(\S+)')
      .firstMatch(_read(_actionPath));
  return match!.group(1)!;
}

void main() {
  test('AC-1: only the setup action defines an exact Flutter version', () {
    final definers = [
      ..._yamlFilesUnder('.github/workflows'),
      ..._yamlFilesUnder('.github/actions'),
    ].where((file) => file.readAsStringSync().contains('flutter-version'));

    expect(definers.map((file) => file.path), [_actionPath]);
    expect(_pinnedVersion(), matches(RegExp(r'^\d+\.\d+\.\d+$')));
  });

  test('AC-2: every Flutter workflow uses the shared setup action', () {
    for (final path in _flutterWorkflows) {
      final workflow = _read(path);
      expect(workflow, contains(_sharedSetup), reason: path);
      expect(
        workflow,
        isNot(contains('subosito/flutter-action')),
        reason: path,
      );
    }
  });

  test('AC-3: checkout runs before the shared setup action', () {
    for (final path in _flutterWorkflows) {
      final workflow = _read(path);
      final checkout = workflow.indexOf('actions/checkout');
      expect(checkout, isNonNegative, reason: path);
      expect(checkout, lessThan(workflow.indexOf(_sharedSetup)), reason: path);
    }
  });

  test('AC-4: agent.yml keeps the setup_flutter guard on the setup step', () {
    final lines = _read('.github/workflows/agent.yml').split('\n');
    final setupLine = lines.indexWhere((line) => line.contains(_sharedSetup));

    expect(
      lines[setupLine + 1].trim(),
      "if: steps.gate.outputs.go == 'true' && inputs.setup_flutter",
    );
  });

  test('AC-5: every workflow that runs Flutter is a checked workflow', () {
    final runsFlutter = RegExp(r'setup-flutter|flutter (pub|build|test)');
    final flutterWorkflows = _yamlFilesUnder('.github/workflows')
        .where((file) => runsFlutter.hasMatch(file.readAsStringSync()))
        .map((file) => file.path);

    expect(flutterWorkflows, unorderedEquals(_flutterWorkflows));
  });

  test('AC-7: CI enforces the lockfile', () {
    final pubGetLines = _read('.github/workflows/ci.yml')
        .split('\n')
        .where((line) => line.contains('flutter pub get'));

    expect(pubGetLines, isNotEmpty);
    for (final line in pubGetLines) {
      expect(line, contains('flutter pub get --enforce-lockfile'));
    }
  });

  test('AC-9: docs name the pinned version and the bump procedure', () {
    final version = _pinnedVersion();
    final testing = _read('docs/TESTING.md');
    final claude = _read('CLAUDE.md');

    expect(testing, contains(version));
    expect(testing, contains('--enforce-lockfile'));
    expect(testing.toLowerCase(), contains('bump'));
    expect(claude, contains(version));
    expect(claude, contains(_actionPath));
  });

  test('AC-10: the architecture doc states the toolchain pin rule', () {
    final architecture = _read('docs/ARCHITECTURE.md');

    expect(architecture, contains(_actionPath));
    expect(architecture, contains('--enforce-lockfile'));
    expect(architecture, isNot(contains('### ADR-')));
  });

  test('EC-3: no workflow installs Flutter on its own', () {
    for (final file in _yamlFilesUnder('.github/workflows')) {
      final workflow = file.readAsStringSync();
      expect(workflow, isNot(contains('flutter-action')), reason: file.path);
      expect(workflow, isNot(contains('flutter-version')), reason: file.path);
    }
  });
}
