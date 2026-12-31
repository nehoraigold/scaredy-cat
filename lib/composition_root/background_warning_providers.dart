import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/application/warnings/background_warnings.dart';
import 'package:scaredy_cat/application/warnings/create_warning_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_controller.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

/// Everything about warning while the app is not in use: access, where
/// warnings arrive, the movie's pending warnings, and the warning test with
/// its saved answers. Goes below [PlaybackController] and [SettingsSaveStatus].
abstract final class BackgroundWarningProviders {
  static List<SingleChildWidget> build({
    required BackgroundWarningPermission permission,
    required BackgroundWarningScheduler scheduler,
    required WarningTestSender testSender,
    required WarningDestination destination,
    required PreferenceStore preferenceStore,
    required AppVisibility Function() createAppVisibility,
    required AppUse Function() createAppUse,
    required DateTime Function() now,
  }) => [
    Provider<BackgroundWarningPermission>.value(value: permission),
    Provider<WarningDestination>.value(value: destination),
    ChangeNotifierProvider(
      create: (_) => _loaded(WarningTestResultPreference(preferenceStore)),
    ),
    ChangeNotifierProvider(
      create: (_) => _loaded(WarningTestOfferDismissal(preferenceStore)),
    ),
    Provider<CreateWarningTest>(
      create: (context) {
        final result = context.read<WarningTestResultPreference>();
        final saveStatus = context.read<SettingsSaveStatus>();
        // Each visit gets its own visibility, which its controller disposes.
        return () => WarningTestController(
          sender: testSender,
          visibility: createAppVisibility(),
          result: result,
          saveStatus: saveStatus,
          now: now,
        );
      },
    ),
    // Read by nothing: it lives for its side effects and its lifetime.
    Provider(
      lazy: false,
      create: (context) => BackgroundWarnings(
        playback: context.read<PlaybackController>(),
        scheduler: scheduler,
        appUse: createAppUse(),
        now: now,
      ),
      dispose: (_, BackgroundWarnings warnings) => warnings.dispose(),
    ),
  ];

  static T _loaded<T extends StoredChoice<Object>>(T preference) {
    unawaited(preference.load());
    return preference;
  }
}
