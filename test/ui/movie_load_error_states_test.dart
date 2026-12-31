import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/sample_movies.dart';
import '../fakes/sequenced_movie_reader.dart';
import 'find_logo.dart';
import 'main_screen_harness.dart';

final _retry = find.text(MovieLoadErrorView.retryLabel);

Future<void> _pumpFailed(WidgetTester tester, MovieLoadFailure failure) async {
  await tester.pumpWidget(MainScreenHarness(FakeMovieReader.failing(failure)));
  await tester.pump();
}

void _expectErrorFor(WidgetTester tester, MovieLoadFailure failure) {
  final message = MovieLoadFailureMessage.of(failure);
  expect(find.text(message.title), findsOneWidget);
  expect(find.text(message.detail), findsOneWidget);
  expect(
    findLogo(LogoExpression.frustrated, size: AppSizes.logoStatus),
    findsOneWidget,
  );
  expect(
    find.widgetWithText(PrimaryActionButton, MovieLoadErrorView.retryLabel),
    findsOneWidget,
  );
}

void main() {
  const failures = <String, MovieLoadFailure>{
    'AC-1: a network failure': MovieNetworkFailure(),
    'AC-2: a server failure': MovieServerFailure(503),
    'AC-3: a data failure': MovieDataFailure(),
  };
  for (final MapEntry(key: name, value: failure) in failures.entries) {
    testWidgets(
      '$name, #159 AC-5: the frustrated cat, two lines and Try again',
      (tester) async {
        await _pumpFailed(tester, failure);

        _expectErrorFor(tester, failure);
      },
    );
  }

  testWidgets('AC-2: the server detail names the status code', (tester) async {
    await _pumpFailed(tester, const MovieServerFailure(503));

    expect(find.textContaining('503'), findsOneWidget);
  });

  testWidgets('AC-5: Try again loads once, shows loading, then the list', (
    tester,
  ) async {
    final pending = PendingMovieReader();
    final reader = SequencedMovieReader([
      FakeMovieReader.failing(const MovieNetworkFailure()),
      pending,
    ]);
    await tester.pumpWidget(MainScreenHarness(reader));
    // #229: each state change cross-fades.
    await tester.pumpAndSettle();

    await tester.tap(_retry);
    await tester.pump();

    expect(reader.callCount, 2);
    expect(find.byType(MovieListLoadingView), findsOneWidget);
    pending.complete(SampleMovies.two);
    await tester.pumpAndSettle();
    expect(find.text(SampleMovies.haunting.title), findsOneWidget);
    // #159 E-4: only the header's cat is left once the list loads.
    expect(findLogo(LogoExpression.frustrated), findsNothing);
    expect(findLogo(LogoExpression.normal), findsOneWidget);
  });

  testWidgets('AC-6: a second, different failure replaces the first copy', (
    tester,
  ) async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    await tester.pumpWidget(MainScreenHarness(reader));
    await tester.pump();

    reader.failNext(const MovieServerFailure(503));
    await tester.tap(_retry);
    await tester.pump();

    _expectErrorFor(tester, const MovieServerFailure(503));
    final stale = MovieLoadFailureMessage.of(const MovieNetworkFailure());
    expect(find.text(stale.title), findsNothing);
    expect(find.text(stale.detail), findsNothing);
  });

  testWidgets('AC-24: rapid taps on Try again start one load', (tester) async {
    final reader = SequencedMovieReader([
      FakeMovieReader.failing(const MovieNetworkFailure()),
      PendingMovieReader(),
    ]);
    await tester.pumpWidget(MainScreenHarness(reader));
    await tester.pump();

    final retrySpot = tester.getCenter(_retry);
    await tester.tap(_retry);
    await tester.tap(_retry);
    await tester.pump();
    await tester.tapAt(retrySpot);
    await tester.pump();

    expect(reader.callCount, 2);
    expect(_retry, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
