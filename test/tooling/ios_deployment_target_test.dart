import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'ios_build_settings.dart';

const _xcodeProject = 'ios/Runner.xcodeproj/project.pbxproj';
const _podfile = 'ios/Podfile';
const _frameworkInfo = 'ios/Flutter/AppFrameworkInfo.plist';

String _read(String path) => File(path).readAsStringSync();

String _templateTarget() {
  final template = flutterIosTemplateFile(
    Platform.environment,
    templateXcodeProject,
  );
  return deploymentTargets(template.readAsStringSync()).toSet().single;
}

Matcher _throwsRunThroughFlutterTest() => throwsA(
  isA<StateError>().having(
    (error) => error.message,
    'message',
    contains('must run through `flutter test`'),
  ),
);

void main() {
  test('AC-1: every Xcode build configuration uses the template target', () {
    final targets = deploymentTargets(_read(_xcodeProject));

    expect(targets, hasLength(3));
    expect(targets, everyElement(_templateTarget()));
  });

  test('AC-1: a configuration left on an old target is caught', () {
    const project =
        'IPHONEOS_DEPLOYMENT_TARGET = 15.0;\n'
        'IPHONEOS_DEPLOYMENT_TARGET = 12.0;\n';

    expect(deploymentTargets(project), ['15.0', '12.0']);
  });

  test('AC-2: the Podfile platform line is uncommented and matches', () {
    expect(podfilePlatform(_read(_podfile)), _templateTarget());
  });

  test('AC-2: a commented-out platform line does not count', () {
    expect(podfilePlatform("# platform :ios, '15.0'\n"), isNull);
    expect(podfilePlatform("platform :ios, '15.0'\n"), '15.0');
  });

  test('AC-3: AppFrameworkInfo.plist has no MinimumOSVersion', () {
    expect(_read(_frameworkInfo), isNot(contains('MinimumOSVersion')));
  });

  test('AC-4: a missing FLUTTER_ROOT fails instead of passing', () {
    expect(
      () => flutterIosTemplateFile({}, templateXcodeProject),
      _throwsRunThroughFlutterTest(),
    );
    expect(
      () => flutterIosTemplateFile({'FLUTTER_ROOT': ''}, templateXcodeProject),
      _throwsRunThroughFlutterTest(),
    );
  });

  test('AC-4: a missing template fails instead of passing', () {
    final emptyRoot = Directory.systemTemp.createTempSync('no_flutter');
    addTearDown(() => emptyRoot.deleteSync(recursive: true));

    expect(
      () => flutterIosTemplateFile({
        'FLUTTER_ROOT': emptyRoot.path,
      }, templateXcodeProject),
      _throwsRunThroughFlutterTest(),
    );
  });
}
