import 'dart:io';

/// Copies every fake command in the folder [from] to [bin], as executables.
void installFakeCommands({required String from, required Directory bin}) {
  bin.createSync();
  for (final fake in Directory(from).listSync().cast<File>()) {
    final copy = fake.copySync('${bin.path}/${fake.uri.pathSegments.last}');
    final chmod = Process.runSync('chmod', ['+x', copy.path]);
    if (chmod.exitCode != 0) throw StateError('${chmod.stderr}');
  }
}
