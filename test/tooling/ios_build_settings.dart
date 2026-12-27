import 'dart:io';

/// The pinned Flutter iOS app template's Xcode project.
const templateXcodeProject = 'Runner.xcodeproj/project.pbxproj.tmpl';

/// The file at [relativePath] (`/`-separated) in the pinned Flutter's iOS app
/// template, found through `FLUTTER_ROOT` in [environment], which
/// `flutter test` always sets.
File flutterIosTemplateFile(
  Map<String, String> environment,
  String relativePath,
) {
  final flutterRoot = environment['FLUTTER_ROOT'];
  if (flutterRoot == null || flutterRoot.isEmpty) {
    throw StateError(
      'FLUTTER_ROOT is not set: tooling tests must run through `flutter test`.',
    );
  }
  final template = File(
    [
      flutterRoot,
      'packages',
      'flutter_tools',
      'templates',
      'app',
      'ios.tmpl',
      ...relativePath.split('/'),
    ].join(Platform.pathSeparator),
  );
  if (!template.existsSync()) {
    throw StateError(
      'No iOS app template file at ${template.path}: '
      'tooling tests must run through `flutter test`.',
    );
  }
  return template;
}

/// Every `IPHONEOS_DEPLOYMENT_TARGET` value in an Xcode project file.
List<String> deploymentTargets(String xcodeProject) =>
    RegExp(r'IPHONEOS_DEPLOYMENT_TARGET = ([\d.]+);')
        .allMatches(xcodeProject)
        .map((match) => match.group(1)!)
        .toList();

/// The version on the Podfile's uncommented `platform :ios` line, if any.
String? podfilePlatform(String podfile) => RegExp(
  r"^\s*platform :ios, '([\d.]+)'",
  multiLine: true,
).firstMatch(podfile)?.group(1);
