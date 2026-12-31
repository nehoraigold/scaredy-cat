import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('#457 AC-1: composition_root/ replaces app/ in lib/ and test/', () {
    const appRoot = 'lib/composition_root/scaredy_cat_app.dart';
    expect(File(appRoot).existsSync(), isTrue);
    for (final root in ['lib', 'test']) {
      expect(Directory('$root/composition_root').existsSync(), isTrue);
      expect(Directory('$root/app').existsSync(), isFalse, reason: root);
    }
  });

  for (final path in ['lib/domain', 'lib/application', 'lib/data']) {
    test('#457 AC-2, #458 AC-1: $path/ holds only topic folders', () {
      final layer = Directory(path);
      final topics = layer.listSync().whereType<Directory>();

      expect(_dartFilesIn(layer), isEmpty);
      expect(topics, isNotEmpty);
      for (final topic in topics) {
        expect(_dartFilesIn(topic), isNotEmpty, reason: topic.path);
      }
      final names = topics.map(_nameOf);
      expect(names, isNot(contains('shared')));
      expect(names, isNot(contains('utils')));
    });
  }
}

Iterable<File> _dartFilesIn(Directory folder) => folder
    .listSync()
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));

String _nameOf(Directory folder) =>
    folder.uri.pathSegments.lastWhere((segment) => segment.isNotEmpty);
