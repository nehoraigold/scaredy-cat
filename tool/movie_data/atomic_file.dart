import 'dart:io';

/// Writes files so that a run killed halfway never leaves a half-written file
/// that a later run trusts.
abstract final class AtomicFile {
  static void write(File file, String contents, {DateTime? modified}) {
    final temp = File('${file.path}.tmp')
      ..createSync(recursive: true)
      ..writeAsStringSync(contents);
    if (modified != null) temp.setLastModifiedSync(modified);
    temp.renameSync(file.path);
  }
}
