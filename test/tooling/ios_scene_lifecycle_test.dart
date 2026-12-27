import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'ios_build_settings.dart';
import 'ios_scene_setup.dart';

const _sceneManifest = 'UIApplicationSceneManifest';
const _didFinishLaunching = 'didFinishLaunchingWithOptions';
const _didInitializeEngine = 'func didInitializeImplicitFlutterEngine(';
const _registerPlugins =
    'GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)';
const _runnerGroup = '97C146F01CF9000F007C117D';
const _runnerSources = '97C146EA1CF9000F007C117D';

String _read(String path) => File(path).readAsStringSync();
String _infoPlist() => _read('ios/Runner/Info.plist');
String _appDelegate() => _read('ios/Runner/AppDelegate.swift');
String _project() => _read('ios/Runner.xcodeproj/project.pbxproj');
String _template(String path) =>
    flutterIosTemplateFile(Platform.environment, path).readAsStringSync();

void main() {
  test('AC-1: Info.plist has a single-scene manifest with one config', () {
    final manifest = plistDict(_infoPlist(), _sceneManifest)!;

    expect(
      withoutWhitespace(manifest),
      contains('<key>UIApplicationSupportsMultipleScenes</key><false/>'),
    );
    final configs = plistDict(manifest, 'UISceneConfigurations')!;
    expect(topLevelPlistKeys(configs), ['UIWindowSceneSessionRoleApplication']);
    expect('UISceneConfigurationName'.allMatches(configs), hasLength(1));
  });

  test('AC-2: the scene config is the flutter SceneDelegate on Main', () {
    final manifest = withoutWhitespace(
      plistDict(_infoPlist(), _sceneManifest)!,
    );

    expect(
      manifest,
      allOf(
        contains('<key>UISceneConfigurationName</key><string>flutter</string>'),
        contains(
          '<key>UISceneDelegateClassName</key>'
          r'<string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>',
        ),
        contains('<key>UISceneStoryboardFile</key><string>Main</string>'),
      ),
    );
  });

  test('AC-3: the scene manifest equals the pinned template', () {
    final template = plistDict(
      _template('Runner/Info.plist.tmpl'),
      _sceneManifest,
    );

    expect(template, isNotNull);
    expect(
      withoutWhitespace(plistDict(_infoPlist(), _sceneManifest)!),
      withoutWhitespace(template!),
    );
  });

  test('AC-4: SceneDelegate.swift is the template FlutterSceneDelegate', () {
    final sceneDelegate = _read('ios/Runner/SceneDelegate.swift');

    expect(
      sceneDelegate,
      contains('class SceneDelegate: FlutterSceneDelegate'),
    );
    expect(sceneDelegate, _template('Runner/SceneDelegate.swift'));
  });

  test('AC-5: the Runner target compiles SceneDelegate.swift', () {
    final project = _project();

    expect(
      pbxSection(project, 'PBXBuildFile'),
      contains('SceneDelegate.swift in Sources'),
    );
    expect(
      pbxSection(project, 'PBXFileReference'),
      contains('path = SceneDelegate.swift;'),
    );
    expect(
      pbxObject(project, _runnerGroup),
      contains('/* SceneDelegate.swift */,'),
    );
    expect(
      pbxObject(project, _runnerSources),
      contains('SceneDelegate.swift in Sources'),
    );
  });

  test('AC-5: every object ID in project.pbxproj is unique', () {
    final ids = pbxObjectIds(_project());

    expect(ids, isNotEmpty);
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('AC-6: plugins register in didInitializeImplicitFlutterEngine', () {
    final appDelegate = _appDelegate();

    expect(
      appDelegate,
      contains('FlutterAppDelegate, FlutterImplicitEngineDelegate'),
    );
    expect(
      swiftFunctionBody(appDelegate, _didInitializeEngine),
      contains(_registerPlugins),
    );
  });

  test('AC-7: the notification delegate is set before super launches', () {
    final body = swiftFunctionBody(_appDelegate(), _didFinishLaunching)!;
    final delegateAt = body.indexOf(
      'UNUserNotificationCenter.current().delegate =',
    );
    final superAt = body.indexOf('super.application(application');

    expect(delegateAt, isNonNegative);
    expect(superAt, greaterThan(delegateAt));
  });
}
