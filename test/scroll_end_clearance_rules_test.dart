import 'package:flutter_test/flutter_test.dart';

import 'architecture/source_file.dart';

const _home = 'ui/components/scrolling/scroll_end_clearance.dart';

/// `AppSpacing.screenEdge` added to the bar area read from `MediaQuery`,
/// in either order, across line breaks.
final _clearanceSum = RegExp(
  r'AppSpacing\.screenEdge\s*\+\s*MediaQuery\.paddingOf\(context\)\.bottom'
  r'|MediaQuery\.paddingOf\(context\)\.bottom\s*\+\s*AppSpacing\.screenEdge',
);

void main() {
  test('AC-2: only scroll_end_clearance.dart adds the screen edge to the bar '
      'area', () {
    final adders = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.libPath.startsWith('ui/') &&
            _clearanceSum.hasMatch(file.source))
          file.libPath,
    ];

    expect(adders, [_home]);
  });

  test('AC-2: the scan finds the old expression in either order', () {
    for (final stale in [
      'final bottom = AppSpacing.screenEdge + MediaQuery.paddingOf(context).bottom;',
      'padding: MediaQuery.paddingOf(context).bottom +\n    AppSpacing.screenEdge,',
    ]) {
      expect(_clearanceSum.hasMatch(stale), isTrue, reason: stale);
    }
  });
}
