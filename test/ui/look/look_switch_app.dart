import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/composition_root/app_home.dart';
import 'package:scaredy_cat/composition_root/background_warning_providers.dart';
import 'package:scaredy_cat/composition_root/keep_screen_on_providers.dart';
import 'package:scaredy_cat/composition_root/movie_list_providers.dart';
import 'package:scaredy_cat/composition_root/playback_providers.dart';
import 'package:scaredy_cat/composition_root/saved_session_providers.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/composition_root/settings_providers.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_override.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

/// [app] with a theme above its Navigator that follows [look], which is where
/// the app itself will switch looks. Until it does, this repeats [app]'s
/// providers.
class LookSwitchApp extends StatelessWidget {
  const LookSwitchApp({required this.app, required this.look, super.key});

  final ScaredyCatApp app;
  final ValueListenable<AppLook> look;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<BuildInfo>.value(value: app.buildInfo),
      Provider<SettingsMenu>.value(value: app.settingsMenu),
      Provider<HapticDevice>.value(value: app.haptics.device),
      Provider<TapFeedback>.value(value: app.haptics.tapFeedback),
      ChangeNotifierProvider(create: (_) => MovieSelection()),
      ...SettingsProviders.build(app.preferenceStore),
      ChangeNotifierProvider(create: (_) => MovieSearch()),
      ...PlaybackProviders.build(
        timers: app.playbackTimers,
        alert: app.haptics.jumpScareAlert,
        tapFeedback: app.haptics.tapFeedback,
        createAppUse: app.device.createAppUse,
      ),
      ...KeepScreenOnProviders.build(
        preferenceStore: app.preferenceStore,
        wakeLock: app.device.screenWakeLock,
        createAppVisibility: app.device.createAppVisibility,
      ),
      ...BackgroundWarningProviders.build(
        ports: app.backgroundWarnings,
        preferenceStore: app.preferenceStore,
        createAppVisibility: app.device.createAppVisibility,
        createAppUse: app.device.createAppUse,
        now: app.now,
      ),
      ...MovieListProviders.build(
        sources: app.movieListSources,
        createAppVisibility: app.device.createAppVisibility,
        now: app.now,
      ),
      ...SavedSessionProviders.build(
        preferenceStore: app.preferenceStore,
        scheduler: app.backgroundWarnings.scheduler,
        now: app.now,
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.build(),
      builder: (_, child) => LookSwitch(
        look: look,
        child: ReduceMotionOverride(child: child),
      ),
      home: const AppHome(),
    ),
  );
}

/// The theme of whatever [look] is now, around [child].
class LookSwitch extends StatelessWidget {
  const LookSwitch({required this.look, required this.child, super.key});

  final ValueListenable<AppLook> look;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: look,
    builder: (_, look, child) => Theme(
      data: AppTheme.build(look: look),
      child: child!,
    ),
    child: child,
  );
}
