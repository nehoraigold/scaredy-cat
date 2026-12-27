import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'cocoapods_leftovers.dart';
import 'ios_build_settings.dart';
import 'pbx_structure.dart';

const _project = 'ios/Runner.xcodeproj/project.pbxproj';
const _workspace = 'ios/Runner.xcworkspace/contents.xcworkspacedata';
const _debugConfig = '9740EEB21CF90195004384FC /* Debug.xcconfig */';
const _releaseConfig = '7AFA3C8E1D35360C0083082E /* Release.xcconfig */';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('AC-1: the iOS project has no CocoaPods leftovers', () {
    expect(cocoaPodsLeftovers(Directory('ios')), isEmpty);
  });

  test('AC-2: project.pbxproj has no CocoaPods phases or products', () {
    final project = _read(_project);
    const leftovers = [
      'Pods_Runner',
      'Pods_RunnerTests',
      '[CP]',
      'Check Pods Manifest.lock',
      'Embed Pods Frameworks',
      'Pods-Runner',
    ];

    for (final leftover in leftovers) {
      expect(project, isNot(contains(leftover)), reason: leftover);
    }
  });

  test('AC-2: the Runner configurations keep the Flutter xcconfigs', () {
    final project = _read(_project);

    expect(
      'baseConfigurationReference = $_debugConfig'.allMatches(project),
      hasLength(1),
    );
    expect(
      'baseConfigurationReference = $_releaseConfig'.allMatches(project),
      hasLength(2),
    );
  });

  test('AC-3: the Flutter xcconfigs only include Generated.xcconfig', () {
    for (final mode in ['Debug', 'Release']) {
      final config = _read('ios/Flutter/$mode.xcconfig');

      expect(config, isNot(contains('Pods')), reason: mode);
      expect(config, contains('#include "Generated.xcconfig"'), reason: mode);
    }
  });

  test('AC-4: the workspace references only the Runner project', () {
    final workspace = _read(_workspace);

    expect(workspace, isNot(contains('Pods')));
    expect(workspace, contains('location = "group:Runner.xcodeproj"'));
  });

  test('AC-6: the deployment target check no longer mentions the Podfile', () {
    for (final path in [
      'test/tooling/ios_deployment_target_test.dart',
      'test/tooling/ios_build_settings.dart',
    ]) {
      expect(_read(path), isNot(contains('Podfile')), reason: path);
      expect(_read(path), isNot(contains('podfilePlatform')), reason: path);
    }
  });

  test('AC-6: a project without a deployment target is caught', () {
    final project = _read(_project)
        .replaceAll(RegExp(r'\s*IPHONEOS_DEPLOYMENT_TARGET = [\d.]+;'), '');

    expect(deploymentTargets(_read(_project)), hasLength(3));
    expect(deploymentTargets(project), isEmpty);
  });

  test('E-4: every object ID project.pbxproj references is defined', () {
    expect(danglingPbxIds(_read(_project)), isEmpty);
  });

  test('E-4: project.pbxproj braces and parentheses balance', () {
    expect(hasBalancedPbxBrackets(_read(_project)), isTrue);
  });

  test('E-4: a dangling ID and an unclosed brace are caught', () {
    const project =
        '\t\t97C146EE1CF9000F007C117D /* A */ = {isa = PBXGroup; children = (\n'
        '\t\t\tA9557FBC6EC5A977A94FF338 /* gone */,\n'
        '\t\t); name = "{";\n';

    expect(danglingPbxIds(project), {'A9557FBC6EC5A977A94FF338'});
    expect(hasBalancedPbxBrackets(project), isFalse);
    expect(hasBalancedPbxBrackets('$project\t\t};\n'), isTrue);
  });
}
