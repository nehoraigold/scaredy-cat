import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

ProcessResult _listBrowserTests([List<String> arguments = const []]) =>
    Process.runSync('dart', [
      'run',
      'tool/list_browser_tests.dart',
      ...arguments,
    ]);

void main() {
  test('AC-10: prints the browser tests on one line and nothing else', () {
    final result = _listBrowserTests();
    final output = '${result.stdout}';

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(output.trimRight().split('\n'), hasLength(1));
    expect(
      output.trim().split(' '),
      contains('test/data/shared_preferences_store_web_test.dart'),
    );
  });

  test('AC-11: an empty scan exits non-zero with the reason on stderr', () {
    final temp = Directory.systemTemp.createTempSync('no_browser_tests');
    addTearDown(() => temp.deleteSync(recursive: true));

    final result = _listBrowserTests([temp.path]);

    expect(result.exitCode, isNot(0));
    expect('${result.stdout}', isEmpty);
    expect('${result.stderr}', contains(temp.path));
  });
}
