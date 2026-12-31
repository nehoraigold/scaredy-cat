import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../find_back_button.dart';

final _movie = movieWithScaresAt('Movie A', [seconds(5)]);

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

void _expectOnList() {
  expect(find.byType(MoviesScreen), findsOneWidget);
  expect(find.byType(MovieScreen), findsNothing);
}

Future<AppHarness> _openMovie(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  return app;
}

void main() {
  testWidgets('AC-1: opening a movie pushes a route', (tester) async {
    await _openMovie(tester);

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
    expect(_navigator(tester).canPop(), isTrue);
  });

  testWidgets('AC-2: system Back returns to the list', (tester) async {
    await _openMovie(tester);

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isTrue);
    _expectOnList();
  });

  group('AC-3: the on-screen back button matches system Back', () {
    final ways = <String, Future<void> Function(WidgetTester)>{
      'the glass back button': (tester) => tester.tap(screenBackButton),
      'maybePop': (tester) => _navigator(tester).maybePop(),
    };
    for (final MapEntry(key: name, value: goBack) in ways.entries) {
      testWidgets('AC-3: $name returns to the list', (tester) async {
        await _openMovie(tester);

        await goBack(tester);
        await tester.pumpAndSettle();

        _expectOnList();
        expect(_navigator(tester).canPop(), isFalse);
      });
    }
  });

  testWidgets('AC-4: Back from the list is not swallowed', (tester) async {
    await AppHarness([_movie]).pump(tester);

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isFalse);
    _expectOnList();
  });

  testWidgets('E-1: a double tap in one frame pushes one route', (
    tester,
  ) async {
    await AppHarness([_movie]).pump(tester);

    await tester.tap(find.text(_movie.title));
    await tester.tap(find.text(_movie.title), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    _expectOnList();
    expect(_navigator(tester).canPop(), isFalse);
  });

  testWidgets('E-2: rapid open and Back ends on the list', (tester) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);

    for (var round = 0; round < 5; round++) {
      await tester.tap(find.text(_movie.title));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    _expectOnList();
    expect(_navigator(tester).canPop(), isFalse);
  });

  testWidgets('E-3: Back during the push animation ends on the list', (
    tester,
  ) async {
    await AppHarness([_movie]).pump(tester);

    await tester.tap(find.text(_movie.title));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    _expectOnList();
  });

  testWidgets('E-4: the movie page covers the navigation bar', (tester) async {
    final app = await _openMovie(tester);
    expect(find.byType(GlassTabBar), findsNothing);

    await app.systemBack(tester);

    expect(find.byType(GlassTabBar), findsOneWidget);
  });
}
