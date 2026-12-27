import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import '../../golden_fonts/manifest_font_source.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

const _sample = 'ScaredyCat 0:42';
const _missingFamily = 'NoSuchFamily';

Widget _sampleIn(String family) => Text(
  _sample,
  key: ValueKey(family),
  style: AppTypography.textTheme.headlineSmall!.copyWith(fontFamily: family),
);

void main() {
  test('#199 AC-22: the font manifest lists the display family', () async {
    final families = await ManifestFontSource(rootBundle).read();

    expect(families.keys, contains(AppTypography.displayFamily));
  });

  testWidgets('#199 AC-22, E-3: display text is measured in the real font', (
    tester,
  ) async {
    await tester.pumpWidget(
      GoldenFrame(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sampleIn(AppTypography.displayFamily),
            _sampleIn(_missingFamily),
          ],
        ),
      ),
    );

    double widthOf(String family) =>
        tester.getSize(find.byKey(ValueKey(family))).width;
    expect(
      widthOf(AppTypography.displayFamily),
      isNot(widthOf(_missingFamily)),
    );
  });

  testGolden(
    '#199 AC-22: display text renders in Bricolage Grotesque',
    goldenFile: 'goldens/components/display_font.png',
    surface: const Size(360, 120),
    pumpState: (tester) => tester.pumpWidget(
      GoldenFrame(
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: Text(_sample, style: AppTypography.textTheme.headlineSmall),
        ),
      ),
    ),
  );
}
