import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'architecture/architecture_check.dart';
import 'architecture/layer.dart';
import 'architecture/source_file.dart';
import 'architecture/todo_format.dart';

Iterable<File> _dartFilesUnder(String directory) =>
    Directory(directory)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

void main() {
  test('AC-3: the global HTTP client is gone', () {
    expect(File('lib/http/client.dart').existsSync(), isFalse);
    for (final file in _dartFilesUnder('lib')) {
      expect(
        file.readAsStringSync(),
        isNot(contains('final client')),
        reason: file.path,
      );
    }
  });

  test(
    'AC-3: only the data layer and composition root import package:http',
    () {
      const httpFree = ['lib/domain', 'lib/application', 'lib/ui'];
      for (final directory in httpFree) {
        for (final file in _dartFilesUnder(directory)) {
          expect(
            file.readAsStringSync(),
            isNot(contains('package:http')),
            reason: file.path,
          );
        }
      }
    },
  );

  test('AC-7: dead code and the unused english_words package are gone', () {
    expect(File('lib/screens/watch_movie_screen.dart').existsSync(), isFalse);
    expect(File('lib/utils/utils.dart').existsSync(), isFalse);
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('english_words')),
    );
    expect(
      File('pubspec.lock').readAsStringSync(),
      isNot(contains('english_words')),
    );
    for (final file in _dartFilesUnder('lib')) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('utils/utils.dart')), reason: file.path);
      expect(source, isNot(contains('english_words')), reason: file.path);
    }
  });

  test('AC-8: formatDuration is the only duration formatter', () {
    const home = 'lib/ui/formatting/format_duration.dart';
    final definition = RegExp(r'^String formatDuration\(', multiLine: true);
    // The old copies trimmed Duration.toString()'s 7-character microsecond
    // suffix, sometimes across two statements.
    final microsecondTrim = RegExp(r'\.substring\(0, \w+\.length - 7\)');
    for (final file in _dartFilesUnder('lib')) {
      final source = file.readAsStringSync();
      expect(
        source,
        isNot(contains('.toString().substring')),
        reason: file.path,
      );
      expect(source, isNot(contains(microsecondTrim)), reason: file.path);
      expect(source, isNot(contains('durationToString')), reason: file.path);
      final definesFormatter = definition.hasMatch(source);
      expect(definesFormatter, file.path.endsWith(home), reason: file.path);
    }
  });

  test('AC-4 (#115), #399 AC-3: only rating codes and genre initials are '
      'upper-cased in lib/ (#407)', () {
    final upperCasers = _dartFilesUnder('lib')
        .where((file) => file.readAsStringSync().contains('toUpperCase('))
        .map((file) => file.path.replaceAll(r'\', '/'));
    expect(
      upperCasers,
      unorderedEquals([
        'lib/ui/formatting/rating_label.dart',
        'lib/ui/formatting/genre_names.dart',
      ]),
    );
  });

  test('AC-25: only the composition root knows where movies come from', () {
    const sourceAgnostic = ['lib/domain', 'lib/application', 'lib/ui'];
    const sourceDetails = [
      'bundled_movie_reader.dart',
      'http_movie_reader.dart',
      'rootBundle',
    ];
    for (final directory in sourceAgnostic) {
      for (final file in _dartFilesUnder(directory)) {
        final source = file.readAsStringSync();
        for (final detail in sourceDetails) {
          expect(source, isNot(contains(detail)), reason: file.path);
        }
      }
    }
    final rootBundleUsers = _dartFilesUnder('lib')
        .where((file) => file.readAsStringSync().contains('rootBundle'))
        .map((file) => file.path);
    expect(rootBundleUsers, ['lib/composition_root/startup_inputs.dart']);
  });

  test('AC-36 (#141), AC-12 (#355): the two adapters, their queue, details '
      'and the factory use the notification plugin', () {
    final pluginUsers = SourceFile.allUnder('lib')
        .where(
          (file) => file.importedPackages.any(
            (package) =>
                package.startsWith('package:flutter_local_notifications/'),
          ),
        )
        .map((file) => file.libPath)
        .toSet();

    expect(pluginUsers, {
      'data/warnings/local_notification_background_warnings.dart',
      'data/warnings/notification_plugin_queue.dart',
      'data/warnings/local_notification_permissions.dart',
      'data/warnings/jump_scare_notification.dart',
      'composition_root/background_warnings_factory.dart',
    });
  });

  test('AC-1: lib/ holds only the layer folders and main.dart', () {
    final allowed = {
      for (final layer in Layer.values) layer.folder,
      Layer.entryPoint,
    };
    final entries = Directory('lib')
        .listSync()
        .map((entry) => entry.path.replaceAll(r'\', '/').split('/').last)
        .toSet();

    expect(entries.difference(allowed), isEmpty);
  });

  test('AC-3: lib/ui/ holds the screens, and the app root is in '
      'lib/composition_root/', () {
    expect(Directory('lib/ui/screens').existsSync(), isTrue);
    expect(Directory('lib/ui/components').existsSync(), isTrue);
    const root = 'ScaredyCatApp';
    expect(
      _declaresClass('lib/composition_root/scaredy_cat_app.dart', root),
      isTrue,
    );
    expect(_declaresClass('lib/main.dart', root), isFalse);
    final main = File('lib/main.dart').readAsStringSync();
    expect(_topLevelDeclaration.allMatches(main), hasLength(1));
  });

  test('AC-4: test/ mirrors the lib/ layers', () {
    const folders = ['domain', 'data', 'application', 'composition_root', 'ui'];
    for (final folder in [...folders, 'ui/screens', 'ui/components']) {
      expect(Directory('test/$folder').existsSync(), isTrue, reason: folder);
    }
    expect(File('test/widget_test.dart').existsSync(), isFalse);
  });

  test('AC-14 and AC-16: lib/ follows the layer rules and the size limit', () {
    final problems = const ArchitectureCheck().problemsIn(
      SourceFile.allUnder('lib'),
    );

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('AC-14 and AC-16 (#22): every to-do marker names an issue', () {
    final problems = [
      for (final directory in ['lib', 'test', 'tool'])
        for (final file in _dartFilesUnder(directory))
          ...const TodoFormat().problemsIn(file.path, file.readAsStringSync()),
    ];

    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}

final _topLevelDeclaration = RegExp(
  r'^(class|enum|mixin|[\w<>]+ \w+\()',
  multiLine: true,
);

bool _declaresClass(String path, String name) =>
    File(path)
        .readAsStringSync()
        .contains(RegExp('^class $name ', multiLine: true));
