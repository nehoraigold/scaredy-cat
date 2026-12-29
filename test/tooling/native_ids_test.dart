import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _bundleId = 'com.nehoraigold.scaredycat';

// Bracketed so a repo-wide search for the old names doesn't match this file.
final _oldNames = RegExp(
  [
    r'com\.exampl[e]',
    'jump_scare_ap[p]',
    'jumpScareAp[p]',
    'Jump Scare Ap[p]',
  ].join('|'),
);

String _read(String path) => File(path).readAsStringSync();

const _platformFolders = ['android', 'ios', 'macos', 'linux', 'windows', 'web'];

const _binaryExtensions = ['.png', '.ico', '.wav'];

// Tracked files only, because generated build files can hold stale names.
Iterable<String> _trackedTextFiles() {
  final listing = Process.runSync('git', ['ls-files', ..._platformFolders]);
  return (listing.stdout as String)
      .split('\n')
      .where((path) => path.isNotEmpty)
      .where((path) => !_binaryExtensions.any(path.endsWith));
}

void main() {
  test('#127 AC-11: no platform folder keeps a template name or ID', () {
    final offenders = _trackedTextFiles().where(
      (path) => _oldNames.hasMatch(_read(path)),
    );

    expect(offenders, isEmpty);
  });

  test('#127 AC-12: Android uses the new ID, package folder and label', () {
    final gradle = _read('android/app/build.gradle');

    expect(gradle, contains('namespace = "$_bundleId"'));
    expect(gradle, contains('applicationId = "$_bundleId"'));
    expect(
      _read(
        'android/app/src/main/kotlin/com/nehoraigold/scaredycat/'
        'MainActivity.kt',
      ),
      startsWith('package $_bundleId\n'),
    );
    expect(
      Directory('android/app/src/main/kotlin/com/example').existsSync(),
      isFalse,
    );
    expect(
      _read('android/app/src/main/AndroidManifest.xml'),
      contains('android:label="ScaredyCat"'),
    );
  });

  test('#127 AC-13: iOS and macOS use the new bundle IDs and name', () {
    final ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);');
    for (final path in [
      'ios/Runner.xcodeproj/project.pbxproj',
      'macos/Runner.xcodeproj/project.pbxproj',
    ]) {
      final found = ids.allMatches(_read(path)).map((match) => match[1]);
      expect(found, everyElement(startsWith(_bundleId)), reason: path);
    }
    expect(
      _read('ios/Runner/Info.plist'),
      contains('<string>ScaredyCat</string>'),
    );
    expect(
      _read('macos/Runner/Configs/AppInfo.xcconfig'),
      contains('PRODUCT_NAME = ScaredyCat'),
    );
  });

  test('#127 AC-14: Linux and Windows use the new binary name and title', () {
    final linux = _read('linux/CMakeLists.txt');

    expect(linux, contains('BINARY_NAME "scaredy_cat"'));
    expect(linux, contains('APPLICATION_ID "$_bundleId"'));
    expect(_read('linux/my_application.cc'), contains('"ScaredyCat"'));
    expect(
      _read('windows/CMakeLists.txt'),
      contains('BINARY_NAME "scaredy_cat"'),
    );
    expect(_read('windows/runner/main.cpp'), contains('L"ScaredyCat"'));
    expect(
      _read('windows/runner/Runner.rc'),
      contains('"ProductName", "ScaredyCat"'),
    );
  });
}
