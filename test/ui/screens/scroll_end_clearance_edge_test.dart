import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../fake_system_insets.dart';
import '../large_text_phone.dart';
import '../main_screen_harness.dart';
import 'about_screen_harness.dart';
import 'movies_screen_harness.dart';
import 'scroll_end_screens_harness.dart';

void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Drags [screen]'s scroll view until it stops at its end.
Future<void> _scrollToEnd(WidgetTester tester, Type screen) async {
  final scrollable = find
      .descendant(of: find.byType(screen), matching: find.byType(Scrollable))
      .first;
  for (var attempt = 0; attempt < 5; attempt++) {
    await tester.drag(scrollable, const Offset(0, -5000));
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(scrollable).position;
    if (position.pixels >= position.maxScrollExtent) return;
  }
}

void main() {
  testWidgets('E-1: the empty Movies view ends with the scroll end clearance', (
    tester,
  ) async {
    _usePhone(tester);
    fakeSystemInsets(tester, homeIndicator: 34);

    await pumpMoviesScreen(tester, const []);

    expectScrollEndClearance(emptyMoviesPadding(tester));
  });

  testWidgets('E-2: About keeps its end padding inside the filled box, with '
      'no gap below it', (tester) async {
    _usePhone(tester);
    fakeSystemInsets(tester, homeIndicator: 34);

    await openAbout(tester);
    await _scrollToEnd(tester, AboutScreen);

    final viewport = find.descendant(
      of: find.byType(AboutScreen),
      matching: find.byType(Scrollable),
    );
    expect(
      tester.getBottomLeft(aboutContentPadding).dy,
      tester.getBottomLeft(viewport.first).dy,
    );
    expect(
      tester.getBottomLeft(inAbout(find.byType(Text)).last).dy,
      tester.getBottomLeft(aboutContentPadding).dy -
          scrollEndClearance(tester.element(aboutContentPadding)),
    );
  });

  testWidgets('E-4: Movies still shows its loading state', (tester) async {
    _usePhone(tester);
    fakeSystemInsets(tester, homeIndicator: 34);

    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

    expect(find.byType(MovieListLoadingView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-4: Movies still shows its failure state', (tester) async {
    _usePhone(tester);
    fakeSystemInsets(tester, homeIndicator: 34);

    await tester.pumpWidget(
      MainScreenHarness(FakeMovieReader.failing(const MovieNetworkFailure())),
    );
    await tester.pump();

    expect(find.byType(MovieLoadErrorView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final screen in scrollEndScreens) {
    testWidgets('E-5: at large text, the end of ${screen.name} scrolls fully '
        'into view above the bottom bar', (tester) async {
      useLargeTextOnPhone(tester);
      fakeSystemInsets(tester, homeIndicator: 34);
      await screen.open(tester);

      await _scrollToEnd(tester, screen.screen);

      final screenBottom = tester.getBottomLeft(find.byType(screen.screen)).dy;
      final clearance = scrollEndClearance(tester.element(screen.last));
      expect(
        tester.getBottomLeft(screen.last).dy,
        lessThanOrEqualTo(screenBottom - clearance),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
