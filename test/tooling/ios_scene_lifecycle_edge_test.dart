import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'ios_scene_setup.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('E-1: plugins register exactly once, never at launch', () {
    final appDelegate = _read('ios/Runner/AppDelegate.swift');

    expect(
      'GeneratedPluginRegistrant.register'.allMatches(appDelegate),
      hasLength(1),
    );
    expect(
      swiftFunctionBody(appDelegate, 'didFinishLaunchingWithOptions'),
      isNot(contains('GeneratedPluginRegistrant')),
    );
  });

  test('E-5: every Info.plist key from before the migration remains', () {
    expect(
      topLevelPlistKeys(_read('ios/Runner/Info.plist')),
      containsAll(_keysBeforeMigration),
    );
  });

  test('E-6: the docs record the scene rule and the bump step', () {
    expect(
      _read('docs/ARCHITECTURE.md'),
      contains(
        'UIScene lifecycle (SceneDelegate, the Info.plist scene manifest, '
        'plugins registered in didInitializeImplicitFlutterEngine)',
      ),
    );
    expect(_read('docs/TESTING.md'), contains('the iOS scene setup'));
  });
}

const _keysBeforeMigration = [
  'CFBundleDevelopmentRegion',
  'CFBundleDisplayName',
  'CFBundleExecutable',
  'CFBundleIdentifier',
  'CFBundleInfoDictionaryVersion',
  'CFBundleName',
  'CFBundlePackageType',
  'CFBundleShortVersionString',
  'CFBundleSignature',
  'CFBundleVersion',
  'LSRequiresIPhoneOS',
  'UILaunchStoryboardName',
  'UIMainStoryboardFile',
  'UISupportedInterfaceOrientations',
  'UISupportedInterfaceOrientations~ipad',
  'CADisableMinimumFrameDurationOnPhone',
  'UIApplicationSupportsIndirectInputEvents',
];
