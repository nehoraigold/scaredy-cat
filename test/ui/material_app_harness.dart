import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/haptic_device.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/tap_feedback.dart';

import '../fakes/fake_background_warning_permission.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_tap_feedback.dart';

const testMovie = Movie(
  title: 'The Haunting',
  jumpScares: [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'Door slams',
      type: JumpScareType.major,
    ),
  ],
);

/// Pumps [child] inside a `material_ui` [MaterialApp] that provides
/// [selection], [visibilitySettings] (spoiler-free over an empty store by
/// default) and a [PlaybackController] over fakes, and returns that
/// controller.
///
/// The providers get these objects through `.value` so they never dispose
/// what they didn't create. The harness disposes what it builds after the
/// test, and a caller that passes [selection] keeps ownership of it.
Future<PlaybackController> pumpInMaterialApp(
  WidgetTester tester,
  Widget child, {
  MovieSelection? selection,
  ScareVisibilitySettings? visibilitySettings,
}) async {
  final movieSelection = selection ?? _ownedSelection();
  final settings =
      visibilitySettings ??
      _owned(ScareVisibilitySettings(InMemoryPreferenceStore()));
  final playback = PlaybackController(
    selection: movieSelection,
    clock: FakePlaybackClock(),
    alert: RecordingJumpScareAlert(),
  );
  addTearDown(playback.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: movieSelection),
        ChangeNotifierProvider.value(value: playback),
        ChangeNotifierProvider.value(value: settings),
        Provider<HapticDevice>.value(value: RecordingHapticDevice()),
        Provider<TapFeedback>.value(value: RecordingTapFeedback()),
        Provider<BackgroundWarningPermission>.value(
          value: FakeBackgroundWarningPermission(),
        ),
      ],
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
  return playback;
}

/// Pumps [widget] through [pumpInMaterialApp] and checks that it throws
/// nothing, such as a layout overflow, and shows [visible].
Future<void> expectRendersCleanly(
  WidgetTester tester,
  Widget widget,
  Finder visible,
) async {
  await pumpInMaterialApp(tester, widget);

  expect(tester.takeException(), isNull);
  expect(visible, findsWidgets);
}

MovieSelection _ownedSelection() => _owned(MovieSelection());

T _owned<T extends ChangeNotifier>(T notifier) {
  addTearDown(notifier.dispose);
  return notifier;
}
