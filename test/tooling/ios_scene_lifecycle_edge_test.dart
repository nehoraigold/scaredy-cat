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
