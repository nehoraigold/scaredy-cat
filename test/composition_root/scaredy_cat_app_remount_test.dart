import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';

import '../fakes/app_builder.dart';
import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/scare_at.dart';
import '../ui/app_harness.dart';
import '../ui/watch_movie.dart';

final _movie = movieWithScaresAt('Movie A', [seconds(5)]);

Future<void> _watch(WidgetTester tester) async {
  await tester.tap(find.text(_movie.title));
  await tester.pumpAndSettle();
  await watchMovie(tester);
}

Future<void> _remountReading(WidgetTester tester, MovieReader reader) async {
  await tester.pumpWidget(buildApp(reader));
  await tester.pump();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(buildApp(reader));
  await tester.pump();
}

void main() {
  testWidgets('AC-24: a remounted app warns once when a scare passes', (
    tester,
  ) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.remount(tester);
    await _watch(tester);

    app.clock
      ..tickAt(seconds(4))
      ..tickAt(seconds(6));
    await tester.pump();

    expect(app.alert.warned, [_movie.jumpScares.single]);
  });

  testWidgets('AC-27, #402: a remount mid-playback stops the old clock and '
      'continues on the new one', (tester) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await _watch(tester);
    final oldClock = app.clock;

    await app.remount(tester);
    oldClock.tickAt(seconds(6));
    await tester.pump();

    expect(app.clock, isNot(same(oldClock)));
    expect(oldClock.isDisposed, isTrue);
    expect(oldClock.isRunning, isFalse);
    expect(app.clock.isRunning, isTrue);
    expect(app.clock.elapsed, Duration.zero);
    expect(app.alert.warned, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-28: a remount while loading still shows loading', (
    tester,
  ) async {
    await _remountReading(tester, PendingMovieReader());

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieListLoadingView), findsOneWidget);
  });

  testWidgets('AC-28: a remount after an error still shows the error', (
    tester,
  ) async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());

    await _remountReading(tester, reader);

    expect(tester.takeException(), isNull);
    expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);
  });

  testWidgets('AC-29: each mount creates and each unmount disposes one clock', (
    tester,
  ) async {
    final app = AppHarness([_movie]);
    const cycles = 4;

    for (var mount = 1; mount <= cycles; mount++) {
      await app.pump(tester);
      await app.openMovie(tester, _movie.title);
      expect(app.createdClocks, hasLength(mount));
      await app.unmount(tester);
      final disposed = app.createdClocks.where((clock) => clock.isDisposed);
      expect(disposed, hasLength(mount));
    }
  });
}
