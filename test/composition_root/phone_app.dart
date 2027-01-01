import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app_factory.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/move_lifecycle.dart';
import '../fakes/scare_at.dart';
import '../fakes/use_shared_preferences_platform.dart';
import '../ui/app_harness.dart';
import '../ui/watch_movie.dart';
import 'crash_reports_app.dart';

/// A phone that plays [movie], or one with [scareTimes], with the shipped
/// app's vibration, notifications and crash reports, which go to [backend].
/// The settings are saved in [preferenceStore].
Future<AppHarness> watchOnPhone(
  WidgetTester tester,
  CrashReportsApp backend, {
  Movie? movie,
  InMemoryPreferenceStore? preferenceStore,
}) async {
  useSharedPreferencesPlatform(InMemorySharedPreferencesAsync.empty());
  moveLifecycleTo(tester, AppLifecycleState.resumed);
  final watched = movie ?? movieWithScaresAt(scaryMovie, scareTimes);
  final app = AppHarness([watched], preferenceStore: preferenceStore)
    ..usesRealLifecycle = true
    ..shipped = ScaredyCatAppFactory.create(backend.harness.inputs);
  // The shipped notifications skip a warning that is already past.
  app.wallClock.current = DateTime.now();
  await app.pump(tester);
  await app.openMovie(tester, watched.title);
  await watchMovie(tester);
  return app;
}

/// Leaves [app] on the real lifecycle while both clocks run on by [away] with
/// no tick, as while suspended, then comes back to a tick.
Future<void> suspendFor(
  WidgetTester tester,
  AppHarness app,
  Duration away,
) async {
  moveLifecycleTo(tester, AppLifecycleState.paused);
  await tester.pump();
  app.wallClock.advance(away);
  app.clock.seekTo(app.clock.elapsed + away);
  moveLifecycleTo(tester, AppLifecycleState.resumed);
  app.clock.emitTick();
  await tester.pumpAndSettle();
}
