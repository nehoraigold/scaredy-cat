import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../fakes/app_builder.dart';
import '../fakes/pending_movie_reader.dart';

void main() {
  testWidgets('AC-7: the app root builds and shows the home screen', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(PendingMovieReader()));

    expect(tester.takeException(), isNull);
    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('About'), findsNothing);
  });

  testWidgets('the navigation bar switches between Movies and Settings', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(PendingMovieReader()));

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(AppMotion.move);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);

    await tester.tap(find.text('Movies'));
    await tester.pump();
    await tester.pump(AppMotion.move);
    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
  });

  testWidgets('AC-8: the theme below MaterialApp is AppTheme', (tester) async {
    await tester.pumpWidget(buildApp(PendingMovieReader()));

    final context = tester.element(find.byType(GlassTabBar));
    final theme = Theme.of(context);
    final expected = AppTheme.build().colorScheme;

    expect(theme, isA<ThemeData>());
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, expected.primary);
    expect(theme.colorScheme.onPrimary, expected.onPrimary);
  });
}
