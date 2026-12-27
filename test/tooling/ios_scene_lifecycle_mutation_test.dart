import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'ios_build_settings.dart';
import 'ios_scene_setup.dart';

const _sceneDelegateSource = 'Runner/SceneDelegate.swift';
const _runnerSources = '97C146EA1CF9000F007C117D';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('E-2: a missing FLUTTER_ROOT or template file fails clearly', () {
    final emptyRoot = Directory.systemTemp.createTempSync('no_flutter');
    addTearDown(() => emptyRoot.deleteSync(recursive: true));
    final failsClearly = throwsA(
      isA<StateError>().having(
        (error) => error.message,
        'message',
        contains('must run through `flutter test`'),
      ),
    );

    expect(
      () => flutterIosTemplateFile({}, _sceneDelegateSource),
      failsClearly,
    );
    expect(
      () => flutterIosTemplateFile({
        'FLUTTER_ROOT': emptyRoot.path,
      }, _sceneDelegateSource),
      failsClearly,
    );
  });

  test('E-3: the shared lookup finds any file under ios.tmpl', () {
    for (final path in [templateXcodeProject, _sceneDelegateSource]) {
      final file = flutterIosTemplateFile(Platform.environment, path);

      expect(file.path, endsWith(path.split('/').last));
      expect(file.path, contains('ios.tmpl'));
    }
  });

  test('E-4: a removed scene manifest is caught', () {
    final plist = _read('ios/Runner/Info.plist').replaceFirst(
      '<key>UIApplicationSceneManifest</key>',
      '<key>SomethingElse</key>',
    );

    expect(plistDict(plist, 'UIApplicationSceneManifest'), isNull);
  });

  test('E-4: SceneDelegate.swift left out of Sources is caught', () {
    final project = _read('ios/Runner.xcodeproj/project.pbxproj');
    final sources = pbxObject(project, _runnerSources);
    final withoutScene = sources
        .split('\n')
        .where((line) => !line.contains('SceneDelegate.swift in Sources'))
        .join('\n');

    expect(sources, contains('SceneDelegate.swift'));
    expect(
      pbxObject(project.replaceFirst(sources, withoutScene), _runnerSources),
      isNot(contains('SceneDelegate.swift')),
    );
  });

  test('E-4: plugin registration moved back to launch is caught', () {
    const appDelegate = '''
  override func application(
    didFinishLaunchingWithOptions launchOptions: Any?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
''';

    expect(
      swiftFunctionBody(appDelegate, 'didFinishLaunchingWithOptions'),
      contains('GeneratedPluginRegistrant'),
    );
    expect(
      swiftFunctionBody(
        appDelegate,
        'func didInitializeImplicitFlutterEngine(',
      ),
      isNull,
    );
  });

  test('E-4: a duplicated pbxproj object ID is caught', () {
    const project =
        '\t\t7884E8672EC3CC0400C636F2 /* A */ = {isa = PBXFileReference; };\n'
        '\t\t7884E8672EC3CC0400C636F2 /* B */ = {isa = PBXFileReference; };\n';
    final ids = pbxObjectIds(project);

    expect(ids, hasLength(2));
    expect(ids.toSet(), hasLength(1));
  });
}
