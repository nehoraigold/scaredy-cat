import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_list_controller.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';

import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/sample_movies.dart';
import '../ui/app_harness.dart';

final _haunting = SampleMovies.haunting.title;
final _quiet = SampleMovies.quietFilm.title;

/// Longer than the fade from the loading view to the list. The saved read is
/// async, so the very first frame is always the loading view.
const _loadingFadeOut = Duration(seconds: 1);

MovieListController _movieList(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<MovieListController>();

/// A backend build whose last run saved only The Haunting.
AppHarness _backendApp() =>
    AppHarness(SampleMovies.two)
      ..saved = FakeSavedMovieListReader.holding([SampleMovies.haunting]);

void main() {
  testWidgets('AC-6: with nothing saved, a failed download shows the error '
      'screen, never other films, and Try again shows the list', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two)
      ..saved = FakeSavedMovieListReader();
    app.reader.failNext(const MovieNetworkFailure());

    await app.pump(tester);
    expect(find.byType(MovieLoadErrorView), findsOneWidget);
    expect(find.text(_haunting), findsNothing);

    app.reader.returnNext(SampleMovies.two);
    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await tester.pumpAndSettle();
    expect(find.text(_haunting), findsOneWidget);
    expect(find.text(_quiet), findsOneWidget);
  });

  testWidgets('AC-8: the saved list shows, not the download', (tester) async {
    final app = _backendApp();

    await app.pump(tester);
    await tester.pump(_loadingFadeOut);

    expect(find.byType(MovieListLoadingView), findsNothing);
    expect(find.text(_haunting), findsOneWidget);
    expect(find.text(_quiet), findsNothing);
    expect(app.reader.callCount, 1);
  });

  testWidgets('AC-14: a failed download with a saved list shows it with no '
      'message', (tester) async {
    final app = _backendApp();
    app.reader.failNext(const MovieServerFailure(503));

    await app.pump(tester);
    await tester.pumpAndSettle();

    expect(find.text(_haunting), findsOneWidget);
    expect(find.byType(MovieLoadErrorView), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(MaterialBanner), findsNothing);
    expect(_movieList(tester).autoDownloadFailure, isA<MovieServerFailure>());
  });

  testWidgets('AC-10: the download appears when the app is reopened', (
    tester,
  ) async {
    final app = _backendApp();
    await app.pump(tester);

    await app.reopenAfter(tester, const Duration(minutes: 5));

    expect(find.text(_quiet), findsOneWidget);
    expect(app.reader.callCount, 1);
  });

  testWidgets('AC-17: a bundled build shows the list and never downloads on '
      'reopen', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);

    await app.reopenAfter(tester, const Duration(hours: 3));

    expect(find.text(_haunting), findsOneWidget);
    expect(app.reader.callCount, 1);
  });

  testWidgets('EC-17: a remount builds a fresh controller that shows the '
      'saved list at once', (tester) async {
    final app = _backendApp();
    await app.pump(tester);
    final first = _movieList(tester);

    await app.remount(tester);
    await tester.pump(_loadingFadeOut);

    expect(_movieList(tester), isNot(same(first)));
    expect(find.byType(MovieListLoadingView), findsNothing);
    expect(find.text(_haunting), findsOneWidget);
  });
}
