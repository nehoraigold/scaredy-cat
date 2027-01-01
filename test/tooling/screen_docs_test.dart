import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'design_docs.dart';
import 'text_expectations.dart';

const _components = 'docs/design/components.md';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('#397 AC-6: no screen file repeats a shared definition', () {
    for (final path in designDocPaths().where((path) => path != _components)) {
      expectNone(_read(path), [
        'statusCardPadding',
        'statusCardGap',
        'statusCardIcon',
        'ExpandChevron',
        'expandIcon',
        'RevealTransition',
        'sheetEdge',
        'AppElevation.sheet',
        'sheetHeading',
        'sheetTextInset',
      ]);
    }
  });
}
