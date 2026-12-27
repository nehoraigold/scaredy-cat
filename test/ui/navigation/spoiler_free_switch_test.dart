import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_setting_row.dart';

import '../../fakes/pending_preference_store.dart';
import '../../fakes/scare_at.dart';
import '../../fakes/three_scare_movie.dart';
import '../app_harness.dart';
import '../expand_scare_list.dart';
import '../material_app_harness.dart';
import '../watch_movie.dart';
import 'now_playing_harness.dart';

Future<void> _toTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// From the playing movie's screen: Back, flip the setting on the Settings
/// tab, then return to the movie through the now-playing bar.
Future<void> _flipSettingMidMovie(WidgetTester tester, AppHarness app) async {
  await app.systemBack(tester);
  await _toTab(tester, 'Settings');
  await tester.tap(find.text(SpoilerFreeSettingRow.title));
  await tester.pumpAndSettle();
  await _toTab(tester, 'Movies');
  await tapBar(tester);
}

void main() {
  testWidgets('AC-34: flipping the setting mid-movie changes only the '
      'description, and the clock keeps its place', (tester) async {
    final app = AppHarness([threeScareMovie]);
    await app.pump(tester);
    await app.openMovie(tester, threeScareMovie.title);
    await watchMovie(tester);
    app.clock.tickAt(seconds(10));
    await tester.pumpAndSettle();
    final clock = app.clock;
    expect(find.text('Door slams'), findsNothing);

    await _flipSettingMidMovie(tester, app);
    expect(find.text('Door slams'), findsOneWidget);
    expect(app.clock, same(clock));
    expect(clock.isRunning, isTrue);
    expect(clock.elapsed, seconds(10));

    await _flipSettingMidMovie(tester, app);
    expect(find.text('Door slams'), findsNothing);
    expect(clock.elapsed, seconds(10));
  });

  testWidgets('AC-35: after the movie ends, prep is collapsed again', (
    tester,
  ) async {
    final app = AppHarness([threeScareMovie]);
    await app.pump(tester);
    await app.openMovie(tester, threeScareMovie.title);
    await expandScareList(tester);
    await watchMovie(tester);
    app.clock.tickAt(threeScareMovie.runtime!);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Back to movies'));
    await tester.pumpAndSettle();
    await app.openMovie(tester, threeScareMovie.title);

    expect(scareListHeader, findsOneWidget);
    expect(find.byType(JumpScareTile), findsNothing);
  });

  testWidgets('AC-36: expansion is not kept after leaving the screen', (
    tester,
  ) async {
    final app = AppHarness([threeScareMovie]);
    await app.pump(tester);
    await app.openMovie(tester, threeScareMovie.title);
    await expandScareList(tester);

    await app.systemBack(tester);
    await app.openMovie(tester, threeScareMovie.title);

    expect(find.byType(JumpScareTile), findsNothing);
  });

  testWidgets('AC-37: toggling the setting leaves prep collapsed', (
    tester,
  ) async {
    final app = AppHarness([threeScareMovie]);
    await app.pump(tester);
    await _toTab(tester, 'Settings');
    await tester.tap(find.text(SpoilerFreeSettingRow.title));
    await tester.pumpAndSettle();
    await _toTab(tester, 'Movies');

    await app.openMovie(tester, threeScareMovie.title);

    expect(scareListHeader, findsOneWidget);
    expect(find.byType(JumpScareTile), findsNothing);
    expect(find.text('3'), findsNothing);
  });

  testWidgets('AC-51: while the read is pending playback shows no '
      'description, then follows a stored off', (tester) async {
    final store = PendingPreferenceStore();
    final settings = ScareVisibilitySettings(store);
    final selection = MovieSelection();
    addTearDown(settings.dispose);
    addTearDown(selection.dispose);
    final loading = settings.load();
    final playback = await pumpInMaterialApp(
      tester,
      const MovieScreen(threeScareMovie),
      selection: selection,
      visibilitySettings: settings,
    );
    selection.select(threeScareMovie);
    playback.start();
    await tester.pumpAndSettle();
    expect(find.text('Minor scare'), findsOneWidget);
    expect(find.text('Door slams'), findsNothing);

    store.completeRead(false);
    await loading;
    await tester.pumpAndSettle();

    expect(find.text('Door slams'), findsOneWidget);
  });
}
