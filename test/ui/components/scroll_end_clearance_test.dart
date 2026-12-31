import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

Future<double> _clearanceWithInset(WidgetTester tester, double inset) async {
  late double clearance;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(padding: EdgeInsets.only(bottom: inset)),
      child: Builder(
        builder: (context) {
          clearance = scrollEndClearance(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return clearance;
}

void main() {
  for (final inset in [0.0, 34.0]) {
    testWidgets('#328 E-9: the clearance is the edge gap plus a $inset inset', (
      tester,
    ) async {
      expect(
        await _clearanceWithInset(tester, inset),
        AppSpacing.screenEdge + inset,
      );
    });
  }
}
