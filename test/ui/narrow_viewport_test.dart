import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/scare_at.dart';
import 'app_harness.dart';
import 'main_screen_harness.dart';
import 'screens/about_screen_harness.dart';

const _narrowSurface = Size(200, 640);
final _longTitle = movieWithScaresAt('The Haunting of Hill House', [
  seconds(5),
]);

void _useNarrowSurface(WidgetTester tester) {
  tester.view.physicalSize = _narrowSurface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the movie screen header fits 200 px with a long title', (
    tester,
  ) async {
    _useNarrowSurface(tester);
    final app = AppHarness([_longTitle]);
    await app.pump(tester);

    await app.openMovie(tester, _longTitle.title);

    expect(tester.takeException(), isNull);
    expect(find.text(_longTitle.title), findsOneWidget);
  });

  testWidgets('the movie list fits 200 px with a long title', (tester) async {
    _useNarrowSurface(tester);
    await AppHarness([_longTitle]).pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(_longTitle.title), findsOneWidget);
  });

  testWidgets('#52 AC-11: About fits 200 px', (tester) async {
    _useNarrowSurface(tester);
    await AppHarness([_longTitle]).pump(tester);

    await openAboutFromSettings(tester);

    expect(tester.takeException(), isNull);
    expect(find.textContaining('This app was created'), findsOneWidget);
  });

  testWidgets('the loading view fits 200 px', (tester) async {
    _useNarrowSurface(tester);

    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

    expect(tester.takeException(), isNull);
    expect(find.textContaining(MovieListLoadingView.message), findsOneWidget);
  });

  testWidgets('the load error view fits 200 px', (tester) async {
    _useNarrowSurface(tester);
    final reader = FakeMovieReader.failing(const MovieServerFailure(503));

    await tester.pumpWidget(MainScreenHarness(reader));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('503'), findsOneWidget);
  });
}
