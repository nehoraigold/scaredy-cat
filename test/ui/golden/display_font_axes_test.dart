import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import 'golden_frame.dart';

const _sample = 'ScaredyCat 1:23:45';
const _countdown = '1:23:45';

TextStyle _at({double opsz = 48, double wght = 700}) => TextStyle(
  fontFamily: AppTypography.displayFamily,
  fontSize: 48,
  fontVariations: [FontVariation.opticalSize(opsz), FontVariation.weight(wght)],
);

/// Lays out each of [styles] unconstrained and returns its width.
Future<List<double>> _widthsOf(
  WidgetTester tester,
  String text,
  List<TextStyle> styles,
) async {
  await tester.pumpWidget(
    GoldenFrame(
      OverflowBox(
        maxWidth: double.infinity,
        alignment: Alignment.topLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, style) in styles.indexed)
              Text(text, key: ValueKey(index), style: style, softWrap: false),
          ],
        ),
      ),
    ),
  );
  return [
    for (final (index, _) in styles.indexed)
      tester.getSize(find.byKey(ValueKey(index))).width,
  ];
}

// Lives here for this folder's real fonts: the placeholder test font has no
// axes, so every width below would be equal.
void main() {
  testWidgets('#245 AC-7: the bundled font is variable and the engine '
      'applies opsz and wght', (tester) async {
    final [large, small, bold, semiBold] = await _widthsOf(tester, _sample, [
      _at(opsz: 96),
      _at(opsz: 12),
      _at(wght: 700),
      _at(wght: 600),
    ]);

    expect(large, lessThan(small));
    expect(bold, greaterThan(semiBold));
  });

  testWidgets('#245 AC-8: the h:mm:ss countdown uses the narrow large-size '
      'letterforms', (tester) async {
    final countdown = AppTypography.countdownLong;
    final smallOptical = countdown.copyWith(
      fontVariations: [
        const FontVariation.opticalSize(12),
        FontVariation.weight(countdown.fontWeight!.value.toDouble()),
      ],
    );

    final [designed, small] = await _widthsOf(tester, _countdown, [
      countdown,
      smallOptical,
    ]);

    expect(designed, lessThan(small));
  });
}
