import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../watch_movie.dart';
import 'look_harness.dart';

/// Opens [movie] in a fresh app that starts in [look], and starts its timer.
Future<LookHarness> startLookTimer(
  WidgetTester tester,
  AppLook look,
  Movie movie,
) async {
  final app = LookHarness([movie], look: look);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await watchMovie(tester);
  return app;
}
