import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AC-11: the shell has no switch', () {
    final shell = File('lib/ui/app_shell.dart').readAsStringSync();

    expect(shell, isNot(contains('switch')));
  });
}
