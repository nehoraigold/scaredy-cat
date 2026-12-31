import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import 'app_builder.dart';
import 'fake_movie_reader.dart';
import 'sample_movies.dart';

void main() {
  testWidgets("#494 AC-9: buildApp shows the given reader's movies", (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(FakeMovieReader.returning(SampleMovies.two)),
    );
    await tester.pump();

    for (final movie in SampleMovies.two) {
      expect(find.text(movie.title), findsOneWidget);
    }
  });

  test("#494 AC-9: buildApp leaves the app's own defaults", () {
    final app = buildApp(FakeMovieReader.returning(const []));

    expect(app.buildInfo, same(BuildInfo.unknown));
    expect(app.settingsMenu, same(SettingsMenu.empty));
    expect(app.now, same(DateTime.now));
  });

  test('#494 AC-9: two built apps share no preference store', () {
    final reader = FakeMovieReader.returning(const []);

    expect(
      buildApp(reader).preferenceStore,
      isNot(same(buildApp(reader).preferenceStore)),
    );
  });
}
