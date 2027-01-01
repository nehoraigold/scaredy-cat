import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../large_text_phone.dart';
import '../movie_row_space.dart';
import '../screens/settings_screen_harness.dart';
import 'tab_state_harness.dart';

const _homeIndicator = 34.0;

void _usePhoneWithHomeIndicator(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  fakeSystemInsets(tester, homeIndicator: _homeIndicator);
  addTearDown(tester.view.reset);
}

/// Drags until the scroll view stops at its end. One drag may stop short,
/// because a lazy list only learns its full length while it scrolls.
Future<void> _scrollToEnd(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).hitTestable().first;
  for (var attempt = 0; attempt < 5; attempt++) {
    await tester.drag(scrollable, const Offset(0, -5000));
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(scrollable).position;
    if (position.pixels >= position.maxScrollExtent) return;
  }
}

double _barTop(WidgetTester tester) =>
    tester.getTopLeft(find.byType(GlassTabBar)).dy;

void main() {
  testWidgets('AC-10: the last movie scrolls clear of the bar', (tester) async {
    _usePhoneWithHomeIndicator(tester);
    await AppHarness(scrollableMovies).pump(tester);

    await _scrollToEnd(tester);

    expect(
      tester.getBottomLeft(find.byType(MovieRow).last).dy,
      lessThanOrEqualTo(_barTop(tester)),
    );
  });

  testWidgets('#467 AC-11: at 2x text, the last movie row scrolls clear of the '
      'bar with its bottom space', (tester) async {
    useLargeTextOnPhone(tester);
    fakeSystemInsets(tester, homeIndicator: _homeIndicator);
    await AppHarness(scrollableMovies).pump(tester);

    await _scrollToEnd(tester);

    final lastRow = find.widgetWithText(MovieRow, scrollableMovies.last.title);
    MovieRowSpace.of(tester, lastRow).expectTextPlusPadding();
    expect(
      tester.getBottomLeft(lastRow).dy,
      lessThanOrEqualTo(_barTop(tester)),
    );
  });

  testWidgets('AC-10, #248: the end of Settings, its About card, scrolls '
      'clear of the bar', (tester) async {
    _usePhoneWithHomeIndicator(tester);
    await AppHarness(const []).pump(tester);
    await tapTab(tester, 'Settings');

    await _scrollToEnd(tester);

    expect(
      tester.getBottomLeft(find.byType(AboutMenuCard)).dy,
      lessThanOrEqualTo(_barTop(tester)),
    );
  });

  testWidgets('AC-10, #247 E-7: the last of many Settings areas scrolls clear '
      'of the bar', (tester) async {
    _usePhoneWithHomeIndicator(tester);
    await pumpSettings(
      tester,
      SettingsMenu([for (var i = 1; i <= 12; i++) sampleArea('Area $i')]),
    );

    await _scrollToEnd(tester);

    expect(
      tester.getBottomLeft(find.widgetWithText(SettingsAreaRow, 'Area 12')).dy,
      lessThanOrEqualTo(_barTop(tester)),
    );
  });

  testWidgets('AC-10, #247 E-6: the last setting on an area screen scrolls '
      'clear of the now-playing bar\'s place', (tester) async {
    _usePhoneWithHomeIndicator(tester);
    await pumpSettings(
      tester,
      SettingsMenu([
        sampleArea('Many', sections: [sampleSection('Long', rowCount: 12)]),
      ]),
    );
    await openArea(tester, 'Many');

    await _scrollToEnd(tester);

    final screen = tester.getSize(find.byType(SettingsAreaScreen)).height;
    expect(
      tester.getBottomLeft(find.text('Long row 12')).dy,
      lessThanOrEqualTo(screen - _homeIndicator),
    );
  });
}
