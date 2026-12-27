import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../architecture/source_file.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

void main() {
  test('AC-25: MovieTile and the old empty text are gone from lib/', () {
    final sources = SourceFile.allUnder('lib');

    expect(
      sources.map((file) => file.libPath),
      isNot(contains('ui/components/movie_tile.dart')),
    );
    for (final file in sources) {
      expect(file.source, isNot(contains('MovieTile')), reason: file.libPath);
      expect(
        file.source,
        isNot(contains("'No movies.'")),
        reason: file.libPath,
      );
    }
  });

  testWidgets('AC-26: a card opens the movie, it plays, and Back lists all', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);

    await app.openMovie(tester, SampleMovies.haunting.title);
    await watchMovie(tester);
    app.clock.tickAt(SampleMovies.haunting.jumpScares.first.time);
    await tester.pump();
    expect(app.alert.warned, SampleMovies.haunting.jumpScares);

    await app.systemBack(tester);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(MovieRow), findsNWidgets(SampleMovies.two.length));
  });
}
