import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'cocoapods_leftovers.dart';

const _project = 'Runner.xcodeproj/project.pbxproj';
const _debugConfig = 'Flutter/Debug.xcconfig';
const _workspace = 'Runner.xcworkspace/contents.xcworkspacedata';

/// A temp copy of the files [cocoaPodsLeftovers] reads, so mutations never
/// touch the repo.
Directory _iosCopy() {
  final root = Directory.systemTemp.createTempSync('ios_copy');
  addTearDown(() => root.deleteSync(recursive: true));
  for (final name in cocoaPodsIntegratedFiles) {
    _file(root, name)
      ..createSync(recursive: true)
      ..writeAsStringSync(File('ios/$name').readAsStringSync());
  }
  return root;
}

File _file(Directory root, String path) => File('${root.path}/$path');

void _insertAfterFirst(Directory root, String path, String line, String add) {
  final file = _file(root, path);
  file.writeAsStringSync(
    file.readAsStringSync().replaceFirst(line, line + add),
  );
}

void main() {
  test('E-1: the unmutated copy has no leftovers', () {
    expect(cocoaPodsLeftovers(_iosCopy()), isEmpty);
  });

  test('E-1: an empty Podfile is caught', () {
    final ios = _iosCopy();
    _file(ios, 'Podfile').writeAsStringSync('');

    expect(cocoaPodsLeftovers(ios), ['ios/Podfile exists']);
  });

  test('E-1: a Podfile.lock is caught', () {
    final ios = _iosCopy();
    _file(ios, 'Podfile.lock').writeAsStringSync('PODS:\n');

    expect(cocoaPodsLeftovers(ios), ['ios/Podfile.lock exists']);
  });

  test('E-1: a Pods include in an xcconfig is caught', () {
    final ios = _iosCopy();
    _file(ios, _debugConfig).writeAsStringSync(
      '#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig"\n'
      '#include "Generated.xcconfig"\n',
    );

    expect(cocoaPodsLeftovers(ios), ['ios/$_debugConfig mentions Pods']);
  });

  test('E-1: a Pods FileRef in the workspace is caught', () {
    final ios = _iosCopy();
    _insertAfterFirst(
      ios,
      _workspace,
      '</FileRef>',
      '\n   <FileRef\n      location = "group:Pods/Pods.xcodeproj">\n   </FileRef>',
    );

    expect(cocoaPodsLeftovers(ios), ['ios/$_workspace mentions Pods']);
  });

  test('E-1: a [CP] phase in project.pbxproj is caught', () {
    final ios = _iosCopy();
    _insertAfterFirst(
      ios,
      _project,
      'buildPhases = (',
      '\n\t\t\t\t2D6BCEFE5D7BD89E731DAC0F /* [CP] Check Pods Manifest.lock */,',
    );

    expect(cocoaPodsLeftovers(ios), ['ios/$_project mentions Pods']);
  });

  test('E-2: a missing iOS file fails clearly instead of passing', () {
    final ios = _iosCopy();
    _file(ios, _project).deleteSync();

    expect(
      () => cocoaPodsLeftovers(ios),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('ios/$_project is missing'),
        ),
      ),
    );
  });

  test('AC-5, E-3: a local Pods folder and .gitignore are not checked', () {
    final ios = _iosCopy();
    _file(ios, 'Pods/Manifest.lock')
      ..createSync(recursive: true)
      ..writeAsStringSync('PODS:\n');
    _file(ios, '.gitignore').writeAsStringSync('**/Pods/\n');

    expect(cocoaPodsLeftovers(ios), isEmpty);
  });
}
