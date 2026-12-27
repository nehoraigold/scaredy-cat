import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/browser_tests/browser_test_files.dart';

void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('browser_tests'));
  tearDown(() => temp.deleteSync(recursive: true));

  void write(String path, String source) => File('${temp.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(source);

  void writeTestOn(String path, String selector) =>
      write(path, "@TestOn('$selector')\nlibrary;\n");

  List<String> scan() => browserTestFiles(temp);

  test('AC-1: a file annotated for the browser matches', () {
    writeTestOn('a_test.dart', 'browser');

    expect(scan(), ['${temp.path}/a_test.dart']);
  });

  test('AC-2: a double-quoted selector matches', () {
    write('a_test.dart', '@TestOn("browser")\nlibrary;\n');

    expect(scan(), ['${temp.path}/a_test.dart']);
  });

  test('AC-3: compound selectors that include the browser match', () {
    writeTestOn('or_test.dart', 'vm || browser');
    writeTestOn('and_test.dart', 'browser && !wasm');

    expect(scan(), ['${temp.path}/and_test.dart', '${temp.path}/or_test.dart']);
  });

  test('AC-4: selectors that exclude the browser, and no annotation, '
      "don't match", () {
    writeTestOn('a_test.dart', 'browser');
    writeTestOn('not_browser_test.dart', '!browser');
    writeTestOn('spaced_not_test.dart', '! browser');
    writeTestOn('vm_test.dart', 'vm');
    write('plain_test.dart', 'void main() {}\n');

    expect(scan(), ['${temp.path}/a_test.dart']);
  });

  test("AC-5: 'browser' outside a top-level @TestOn doesn't match", () {
    writeTestOn('a_test.dart', 'browser');
    write('comment_test.dart', "// @TestOn('browser')\nvoid main() {}\n");
    write('string_test.dart', 'const x = "browser";\n');
    write('indented_test.dart', "  @TestOn('browser')\nlibrary;\n");

    expect(scan(), ['${temp.path}/a_test.dart']);
  });

  test('AC-6: nested matches come back sorted and /-separated', () {
    writeTestOn('z/z_test.dart', 'browser');
    writeTestOn('a/b/c_test.dart', 'browser');
    writeTestOn('m_test.dart', 'browser');

    expect(scan(), [
      '${temp.path}/a/b/c_test.dart',
      '${temp.path}/m_test.dart',
      '${temp.path}/z/z_test.dart',
    ]);
  });

  test('AC-7: a non-Dart file is ignored', () {
    writeTestOn('a_test.dart', 'browser');
    writeTestOn('notes.txt', 'browser');

    expect(scan(), ['${temp.path}/a_test.dart']);
  });

  group('AC-8: an empty scan throws a StateError naming the folder', () {
    final namesTheFolder = isA<StateError>().having(
      (error) => error.message,
      'message',
      contains('browser_tests'),
    );

    test('with an empty folder', () {
      expect(scan, throwsA(namesTheFolder));
    });

    test('with only non-browser tests', () {
      writeTestOn('vm_test.dart', 'vm');

      expect(scan, throwsA(namesTheFolder));
    });
  });

  test('AC-9: the real test folder includes the web storage test', () {
    expect(
      browserTestFiles(Directory('test')),
      contains('test/data/shared_preferences_store_web_test.dart'),
    );
  });
}
