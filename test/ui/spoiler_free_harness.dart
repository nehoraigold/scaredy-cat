import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/domain/movie.dart';

import 'app_harness.dart';
import 'watch_movie.dart';

/// Opens [movie] in a fresh app whose stored spoiler-free setting is
/// [isSpoilerFree], and returns the harness.
Future<AppHarness> openWithSpoilerFree(
  WidgetTester tester,
  Movie movie, {
  required bool isSpoilerFree,
}) async {
  final app = AppHarness([movie]);
  await app.preferenceStore.writeBool(
    ScareVisibilitySettings.spoilerFreeKey,
    value: isSpoilerFree,
  );
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  return app;
}

/// Like [openWithSpoilerFree], then starts the timer.
Future<AppHarness> watchWithSpoilerFree(
  WidgetTester tester,
  Movie movie, {
  required bool isSpoilerFree,
}) async {
  final app = await openWithSpoilerFree(
    tester,
    movie,
    isSpoilerFree: isSpoilerFree,
  );
  await watchMovie(tester);
  return app;
}
