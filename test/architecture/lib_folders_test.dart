import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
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
