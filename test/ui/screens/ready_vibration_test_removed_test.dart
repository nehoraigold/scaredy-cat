import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFiles(String root) =>
    Directory(root)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

void main() {
  test('E-10: the vibration test types and their tests are gone', () {
    final removed = RegExp(
      r'\b(HapticCheckController|HapticCheckStatus|HapticStatusCard)\b',
    );
    for (final file in _dartFiles('lib')) {
      expect(
        file.readAsStringSync(),
        isNot(contains(removed)),
        reason: file.path,
      );
    }
    for (final path in [
      'test/application/haptic_check_controller_test.dart',
      'test/ui/components/haptic_status_card_test.dart',
      'test/ui/components/haptic_status_answers_test.dart',
    ]) {
      expect(File(path).existsSync(), isFalse, reason: path);
    }
  });
}
