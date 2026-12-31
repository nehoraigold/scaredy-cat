import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab_content.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../navigation/tab_motion_harness.dart';

const _label = 'Movies';

Future<void> _pumpContent(WidgetTester tester, double selection) =>
    tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: GlassTabContent(
            label: _label,
            glyph: AppGlyph.movies,
            selection: selection,
          ),
        ),
      ),
    );

TextStyle _style(WidgetTester tester, [Finder? label]) =>
    tester.widget<Text>(label ?? find.text(_label)).style!;

void _expectColorBetween(Color color) {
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
}

void main() {
  testWidgets('E-3: at rest the label uses the exact tokens', (tester) async {
    await _pumpContent(tester, 0);
    expect(
      _style(tester),
      AppGlassTypography.tabLabel.copyWith(color: AppGlassColors.tabUnselected),
    );

    await _pumpContent(tester, 1);
    expect(
      _style(tester),
      AppGlassTypography.tabLabelSelected.copyWith(
        color: AppGlassColors.tabSelected,
      ),
    );
  });

  testWidgets('E-3: at half selection, the color is between the two', (
    tester,
  ) async {
    await _pumpContent(tester, 0.5);

    _expectColorBetween(_style(tester).color!);
  });

  testWidgets('E-3: halfway through a tab tap, the color is between the two', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await startSwitchTo(tester, 'Settings');
    await tester.pump(halfMove);

    _expectColorBetween(_style(tester, inBar(find.text('Settings'))).color!);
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
