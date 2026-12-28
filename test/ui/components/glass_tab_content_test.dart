import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glass_tab_content.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../navigation/tab_motion_harness.dart';

const _label = 'Movies';

/// Pumps an unselected tab and, if [isSelected], then selects it.
Future<void> _pumpContent(
  WidgetTester tester, {
  required bool isSelected,
}) async {
  for (final selection in {false, isSelected}) {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: GlassTabContent(
            label: _label,
            glyph: AppGlyph.movies,
            isSelected: selection,
          ),
        ),
      ),
    );
  }
}

TextStyle _style(WidgetTester tester) =>
    tester.widget<Text>(find.text(_label)).style!;

void main() {
  testWidgets('E-3: at rest the label uses the exact tokens', (tester) async {
    await _pumpContent(tester, isSelected: false);
    expect(
      _style(tester),
      AppGlassTypography.tabLabel.copyWith(color: AppGlassColors.tabUnselected),
    );

    await _pumpContent(tester, isSelected: true);
    await tester.pumpAndSettle();
    expect(
      _style(tester),
      AppGlassTypography.tabLabelSelected.copyWith(
        color: AppGlassColors.tabSelected,
      ),
    );
  });

  testWidgets('E-3: halfway through, the color is between the two', (
    tester,
  ) async {
    await _pumpContent(tester, isSelected: true);
    await tester.pump(AppMotion.move ~/ 2);

    final color = _style(tester).color!;
    expect(color, isNot(AppGlassColors.tabUnselected));
    expect(color, isNot(AppGlassColors.tabSelected));
    expect(
      isBetween(
        color.r,
        AppGlassColors.tabUnselected.r,
        AppGlassColors.tabSelected.r,
      ),
      isTrue,
    );
  });

  testWidgets('E-3: after a switch exactly one tab has the selected style', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await startSwitchTo(tester, 'Settings');
    await tester.pumpAndSettle();

    final selected = [
      for (final tab in tabScreens.keys)
        if (tester.widget<Text>(inBar(find.text(tab))).style!.fontWeight ==
            AppGlassTypography.tabLabelSelected.fontWeight)
          tab,
    ];
    expect(selected, ['Settings']);
  });
}
