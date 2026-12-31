import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _shell = 'lib/ui/app_shell.dart';

String _read(String path) => File(path).readAsStringSync();

Iterable<String> _libSources() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync());

void main() {
  test('AC-11: the template names and files are gone', () {
    expect(File('lib/composition_root/my_app.dart').existsSync(), isFalse);
    expect(File('lib/ui/home_page.dart').existsSync(), isFalse);
    final templateName = RegExp(r'\b(MyApp|MyHomePage)\b');
    for (final source in _libSources()) {
      expect(source, isNot(contains(templateName)));
    }
  });

  test('AC-11: ScaredyCatApp and AppShell exist', () {
    final appRoot = _read('lib/composition_root/scaredy_cat_app.dart');

    expect(appRoot, contains('class ScaredyCatApp '));
    expect(_read(_shell), contains('class AppShell '));
  });

  test('AC-11: the shell has no switch, LayoutBuilder or Set callback', () {
    final shell = _read(_shell);

    expect(shell, isNot(contains('UnimplementedError')));
    expect(shell, isNot(contains('LayoutBuilder')));
    expect(shell, isNot(contains('switch')));
    expect(shell, isNot(contains(RegExp(r'=>\s*\{'))));
  });
}
