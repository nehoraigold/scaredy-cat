import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/text/text_lines_height.dart';

const _style = TextStyle(fontSize: 16, height: 1.45);

/// Pumps three lines of text with [data]'s settings, and returns their real
/// height and the measured one.
Future<(double, double)> _heights(
  WidgetTester tester,
  MediaQueryData data,
) async {
  late double measured;
  await tester.pumpWidget(
    MediaQuery(
      data: data,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: Builder(
            builder: (context) {
              measured = textLinesHeight(context, _style, lines: 3);
              return const Text('L1\nL2\nL3', style: _style);
            },
          ),
        ),
      ),
    ),
  );
  return (tester.getSize(find.byType(Text)).height, measured);
}

void main() {
  for (final scale in [0.85, 1.0, 1.15, 1.5, 2.0, 3.1]) {
    testWidgets('#365: at ${scale}x text, the measured lines are exactly as '
        'high as real ones', (tester) async {
      final (real, measured) = await _heights(
        tester,
        MediaQueryData(textScaler: TextScaler.linear(scale)),
      );

      expect(measured, real);
    });
  }

  testWidgets('#365: the measured lines follow the line spacing the user '
      'asks for', (tester) async {
    final (usual, _) = await _heights(tester, const MediaQueryData());
    final (real, measured) = await _heights(
      tester,
      const MediaQueryData(lineHeightScaleFactorOverride: 2),
    );

    expect(real, greaterThan(usual));
    expect(measured, real);
  });
}
