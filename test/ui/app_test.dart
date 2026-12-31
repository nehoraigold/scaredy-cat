import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_background_warning_permission.dart';
import '../fakes/fake_one_shot_timer.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_screen_wake_lock.dart';
import '../fakes/recording_tap_feedback.dart';
import '../fakes/recording_warning_test_sender.dart';
import '../fakes/test_movie_list_sources.dart';

ScaredyCatApp _app() => ScaredyCatApp(
  movieListSources: TestMovieListSources.bundled(PendingMovieReader()),
  createPlaybackClock: FakePlaybackClock.new,
  jumpScareAlert: RecordingJumpScareAlert(),
  hapticDevice: RecordingHapticDevice(),
  tapFeedback: RecordingTapFeedback(),
  backgroundWarningPermission: FakeBackgroundWarningPermission(),
  backgroundWarningScheduler: RecordingBackgroundWarningScheduler(),
  warningTestSender: RecordingWarningTestSender(),
  warningDestination: WarningDestination.none,
  createAppVisibility: FakeAppVisibility.new,
  createAppUse: FakeAppUse.new,
  createAutoEndTimer: FakeOneShotTimer.new,
  preferenceStore: InMemoryPreferenceStore(),
  screenWakeLock: RecordingScreenWakeLock(),
);

void main() {
  testWidgets('AC-7: the app root builds and shows the home screen', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    expect(tester.takeException(), isNull);
    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('About'), findsNothing);
  });

  testWidgets('the navigation bar switches between Movies and Settings', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(AppMotion.move);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);

    await tester.tap(find.text('Movies'));
    await tester.pump();
    await tester.pump(AppMotion.move);
    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
  });

  testWidgets('AC-8: the theme below MaterialApp is AppTheme', (tester) async {
    await tester.pumpWidget(_app());

    final context = tester.element(find.byType(GlassTabBar));
    final theme = Theme.of(context);
    final expected = AppTheme.build().colorScheme;

    expect(theme, isA<ThemeData>());
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, expected.primary);
    expect(theme.colorScheme.onPrimary, expected.onPrimary);
  });
}
