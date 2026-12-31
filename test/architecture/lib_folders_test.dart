import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final path in [
    'lib/domain',
    'lib/application',
    'lib/data',
    'lib/ui/components',
    'lib/ui/navigation',
    'lib/ui/formatting',
  ]) {
    test('#457 AC-2, #458 AC-1, #455 AC-1: $path/ holds only subfolders', () {
      final parent = Directory(path);
      final subfolders = parent.listSync().whereType<Directory>();

      expect(_dartFilesIn(parent), isEmpty);
      expect(subfolders, isNotEmpty);
      for (final subfolder in subfolders) {
        expect(_dartFilesIn(subfolder), isNotEmpty, reason: subfolder.path);
      }
      final names = subfolders.map(_nameOf);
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
