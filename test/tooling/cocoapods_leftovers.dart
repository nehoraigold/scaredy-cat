import 'dart:io';

/// The CocoaPods files that must not exist under `ios/`.
const cocoaPodsFiles = ['Podfile', 'Podfile.lock'];

/// The tracked `ios/` files that CocoaPods edits when it integrates.
const cocoaPodsIntegratedFiles = [
  'Runner.xcodeproj/project.pbxproj',
  'Flutter/Debug.xcconfig',
  'Flutter/Release.xcconfig',
  'Runner.xcworkspace/contents.xcworkspacedata',
];

/// One message per CocoaPods leftover in the iOS project at [iosRoot], each
/// naming the file. Only the named files are checked, so a gitignored
/// `ios/Pods/` folder or the template `.gitignore` doesn't count.
List<String> cocoaPodsLeftovers(Directory iosRoot) => [
  for (final name in cocoaPodsFiles)
    if (_file(iosRoot, name).existsSync()) 'ios/$name exists',
  for (final name in cocoaPodsIntegratedFiles)
    if (_readRequired(iosRoot, name).contains('Pods'))
      'ios/$name mentions Pods',
];

File _file(Directory iosRoot, String relativePath) => File(
  [iosRoot.path, ...relativePath.split('/')].join(Platform.pathSeparator),
);

String _readRequired(Directory iosRoot, String relativePath) {
  final file = _file(iosRoot, relativePath);
  if (!file.existsSync()) {
    throw StateError('ios/$relativePath is missing, so it cannot be checked.');
  }
  return file.readAsStringSync();
}
