import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _deployScript = '.claude/skills/deploy-ios/deploy.sh';

String _read(String path) => File(path).readAsStringSync();

Iterable<File> _libFiles() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

void main() {
  test('#367 AC-15: lib/ has no version define of its own', () {
    for (final file in _libFiles()) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('APP_VERSION')), reason: file.path);
      expect(source, isNot(contains('FLUTTER_BUILD_')), reason: file.path);
    }
  });

  test('#367 AC-15: iOS takes its version from the Flutter tool', () {
    final plist = _read('ios/Runner/Info.plist');

    expect(plist, contains(r'<string>$(FLUTTER_BUILD_NAME)</string>'));
    expect(plist, contains(r'<string>$(FLUTTER_BUILD_NUMBER)</string>'));
  });

  test('#367 AC-15: pubspec.yaml has one version, with a build number', () {
    final versions = RegExp(
      r'^version:\s*(.*)$',
      multiLine: true,
    ).allMatches(_read('pubspec.yaml')).map((match) => match.group(1)!.trim());

    expect(versions, hasLength(1));
    expect(versions.single, matches(RegExp(r'^\d+\.\d+\.\d+\+\d+$')));
  });

  test('#371 AC-1: deploy-ios passes no version of its own', () {
    final script = _read(_deployScript);

    for (final flag in ['APP_VERSION', '--build-name', '--build-number']) {
      expect(script, isNot(contains(flag)), reason: '$_deployScript: $flag');
    }
    final codeLines = script
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('#'));
    expect(
      codeLines.where((line) => line.contains('pubspec.yaml')),
      isEmpty,
      reason: _deployScript,
    );
  });

  test('#371 AC-2: deploy-ios keeps its other defines', () {
    final script = _read(_deployScript);

    for (final define in ['BACKEND_URL', 'GIT_COMMIT', 'BUILD_TIME']) {
      expect(script, contains('--dart-define=$define='), reason: _deployScript);
    }
  });
}
