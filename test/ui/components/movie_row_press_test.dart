import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/movie_builder.dart';
import '../pressed_fill_probe.dart';
import 'component_harness.dart';

const _insidePadding = AppSpacing.rowVertical / 2;

final _pressPoints = <String, Offset Function(Rect row)>{
  'top': (row) => row.topCenter + const Offset(0, _insidePadding),
  'bottom': (row) => row.bottomCenter - const Offset(0, _insidePadding),
};

void main() {
  for (final MapEntry(key: edge, value: pointIn) in _pressPoints.entries) {
    testWidgets('#467 AC-10: at 2x text, a press in the $edge padding fills '
        'the whole row and taps once', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        MovieRow(
          movie: buildMovie(title: 'Alien', year: '1979'),
          showsScareCount: true,
          onTap: () => taps++,
        ),
        textScale: 2,
      );
      final row = find.byType(MovieRow);
      final rowRect = tester.getRect(row);
      expect(rowRect.height, greaterThan(70));

      final press = await tester.startGesture(pointIn(rowRect));
      await tester.pumpAndSettle();

      final fill = pressedFillIn(row);
      expect(tester.getRect(fill), rowRect);
      expect(
        paintedFillColor(tester, fill),
        AppLook.standard.surface.rowPressed,
      );

      await press.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  }
}
