import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'design_docs.dart';

const _components = 'docs/design/components.md';

List<String> _pathsDefining(String widget) => [
  for (final path in designDocPaths())
    for (final line in File(path).readAsLinesSync())
      if (line.trimLeft().startsWith('- `$widget`')) path,
];

void main() {
  test('#397 AC-1: each shared widget is defined once, in components', () {
    for (final widget in [
      'StatusCard',
      'NotificationStatusCard',
      'ExpandableCardRow',
      'ConfirmSheet',
    ]) {
      expect(_pathsDefining(widget), [_components], reason: widget);
    }
  });
}
