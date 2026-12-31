import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

void main() {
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
