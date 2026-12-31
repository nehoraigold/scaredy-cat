import 'package:flutter_test/flutter_test.dart';

import '../../architecture/source_file.dart';

/// Pressed states are drawn by `PressedFill`, so Material's own highlight,
/// whose fade is fixed and ignores reduce motion, is set in one place only:
/// `InkWell` is built only by SilentTapTarget, which turns that highlight off.
const _home = 'ui/components/buttons/silent_tap_target.dart';
const _forbidden = ['highlightColor:', 'InkResponse(', 'InkWell('];

void main() {
  test('AC-2h, #283 AC-3: highlightColor, InkResponse and InkWell appear in '
      'lib/ui/ only in SilentTapTarget', () {
    final offenders = [
      for (final file in SourceFile.allUnder('lib'))
        if (file.libPath.startsWith('ui/') && file.libPath != _home)
          for (final pattern in _forbidden)
            if (file.source.contains(pattern)) '${file.libPath}: $pattern',
    ];

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('AC-2h: SilentTapTarget itself turns the highlight off', () {
    final home = SourceFile.allUnder('lib')
        .singleWhere((file) => file.libPath == _home);

    expect(
      home.source,
      contains('highlightColor: AppSurfaceColors.noInkHighlight'),
    );
  });
}
