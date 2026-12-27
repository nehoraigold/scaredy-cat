import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tab_dock.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../app_harness.dart';
import '../fake_system_insets.dart';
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
  final scrollable = find.byType(Scrollable).first;
  for (var attempt = 0; attempt < 5; attempt++) {
    await tester.drag(scrollable, const Offset(0, -5000));
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(scrollable).position;
    if (position.pixels >= position.maxScrollExtent) return;
  }
}

double _barTop(WidgetTester tester) =>
    tester.getTopLeft(find.byType(TabDock)).dy;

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

  testWidgets('AC-10: the end of About scrolls clear of the bar', (
    tester,
  ) async {
    _usePhoneWithHomeIndicator(tester);
    await AppHarness(const []).pump(tester);
    await tapTab(tester, 'About');

    await _scrollToEnd(tester);

    expect(
      tester.getBottomLeft(find.text(AboutScreen.body)).dy,
      lessThanOrEqualTo(_barTop(tester)),
    );
  });

  testWidgets('AC-10: the last setting scrolls clear of the bar', (
    tester,
  ) async {
    _usePhoneWithHomeIndicator(tester);
    final saveStatus = SettingsSaveStatus();
    addTearDown(saveStatus.dispose);
    final settings = AppDestination(
      label: 'Settings',
      glyph: AppGlyph.about,
      builder: (_) =>
          SettingsScreen(sections: [sampleSection('Long', rowCount: 12)]),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: saveStatus,
        child: MaterialApp(
          theme: AppTheme.build(),
          home: AppShell(destinations: [settings, settings]),
        ),
      ),
    );

    await _scrollToEnd(tester);

    expect(
      tester.getBottomLeft(find.text('Long row 12')).dy,
      lessThanOrEqualTo(_barTop(tester)),
    );
  });
}
