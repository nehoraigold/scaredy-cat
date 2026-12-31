import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/settings/warning_test_row.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../find_glyph.dart';
import '../screens/settings_screen_harness.dart';
import '../screens/warning_test_harness.dart';

const _labels = {
  WarningTestResult.notTested: 'Not tested yet',
  WarningTestResult.feltOnPhone: 'Felt on your phone',
  WarningTestResult.feltOnWatch: 'Felt on your watch',
  WarningTestResult.notFelt: 'Not felt',
};

void main() {
  for (final destination in [
    WarningDestination.phoneOrWatch,
    WarningDestination.phone,
  ]) {
    testWidgets('AC-1: with $destination, a second untitled card holds the '
        'row, with a chevron, heard as one button', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWarningsFor(tester, destination: destination);

      expect(find.byType(DividedCard), findsNWidgets(2));
      expect(
        find.descendant(of: find.byType(DividedCard).last, matching: testRow),
        findsOneWidget,
      );
      expect(find.byType(SectionHeading), findsNothing);
      expect(
        find.descendant(of: testRow, matching: findGlyph(AppGlyph.rowChevron)),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(testRow),
        isSemantics(
          label: '${WarningTestRow.title}, Not tested yet',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });
  }

  testWidgets('AC-2: with no background warnings, the row and its card are '
      'absent', (tester) async {
    await pumpWarningsFor(tester, destination: WarningDestination.none);

    expect(find.text(WarningTestRow.title), findsNothing);
    expect(find.byType(DividedCard), findsOneWidget);
  });

  for (final MapEntry(key: result, value: label) in _labels.entries) {
    testWidgets('AC-3: a saved $result reads "$label"', (tester) async {
      await pumpWarningsFor(tester, stored: result);

      expect(testRowResult(tester), label);
    });
  }

  testWidgets('AC-4: with no saved value, the line reads Not tested yet', (
    tester,
  ) async {
    await pumpWarningsFor(tester);

    expect(testRowResult(tester), 'Not tested yet');
  });

  testWidgets('AC-4: a result saved while Warnings shows updates the line', (
    tester,
  ) async {
    await pumpWarningsFor(tester);

    await tester
        .element(testRow)
        .read<WarningTestResultPreference>()
        .recordResult(WarningTestResult.feltOnWatch);
    await tester.pump();

    expect(testRowResult(tester), 'Felt on your watch');
  });

  testWidgets('AC-6: tapping the row opens the test screen', (tester) async {
    await pumpWarningsFor(tester);

    await openWarningTest(tester);

    expect(testScreen, findsOneWidget);
  });

  testWidgets('AC-6: a rapid double tap pushes one route only', (tester) async {
    final app = await pumpWarningsFor(tester);

    await tester.tap(testRow);
    await tester.tap(testRow, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(testScreen, findsOneWidget);

    await app.systemBack(tester);
    expect(testScreen, findsNothing);
    expect(find.text(WarningsArea.title), findsOneWidget);
  });

  testWidgets('AC-28: a saved answer shows after a restart', (tester) async {
    final app = await pumpWarningsFor(tester);
    await tester
        .element(testRow)
        .read<WarningTestResultPreference>()
        .recordResult(WarningTestResult.notFelt);

    await app.remount(tester);
    await tapBarTab(tester, 'Settings');
    await openArea(tester, WarningsArea.title);

    expect(testRowResult(tester), 'Not felt');
  });
}
