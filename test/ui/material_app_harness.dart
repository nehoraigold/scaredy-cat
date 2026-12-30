import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/preferred_scare_warnings.dart';
import 'package:scaredy_cat/application/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/domain/haptic_device.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/domain/tap_feedback.dart';
import 'package:scaredy_cat/domain/warning_destination.dart';

import '../fakes/fake_background_warning_permission.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/movie_builder.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_tap_feedback.dart';

final testMovie = buildMovie(
  title: 'The Haunting',
  jumpScares: const [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'Door slams',
      type: JumpScareType.major,
    ),
  ],
);

/// Pumps [child] inside a `material_ui` [MaterialApp] that provides
/// [selection], [movieSearch] (a new closed one by default), [buildInfo],
/// [scareVisibility], a [PlaybackController] over fakes and Ready's warning
/// test offer inputs (no background warnings), and returns that controller.
///
/// The providers get these objects through `.value` so they never dispose
/// what they didn't create. The harness disposes what it builds after the
/// test, and a caller that passes [selection] keeps ownership of it.
Future<PlaybackController> pumpInMaterialApp(
  WidgetTester tester,
  Widget child, {
  MovieSelection? selection,
  MovieSearch? movieSearch,
  BuildInfo buildInfo = BuildInfo.unknown,
  ScareVisibility scareVisibility = ScareVisibility.everything,
}) async {
  final movieSelection = selection ?? _ownedSelection();
  final playback = PlaybackController(
    selection: movieSelection,
    clock: FakePlaybackClock(),
    warnings: PreferredScareWarnings(
      alert: RecordingJumpScareAlert(),
      leadTime: const AlwaysStoppedAnimation(Duration.zero),
      scareFilter: const AlwaysStoppedAnimation(ScareFilter.all),
    ),
  );
  addTearDown(playback.dispose);
  final search = movieSearch ?? _ownedSearch();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: movieSelection),
        ChangeNotifierProvider.value(value: search),
        ChangeNotifierProvider.value(value: playback),
        Provider<BuildInfo>.value(value: buildInfo),
        Provider<HapticDevice>.value(value: RecordingHapticDevice()),
        Provider<TapFeedback>.value(value: RecordingTapFeedback()),
        Provider<BackgroundWarningPermission>.value(
          value: FakeBackgroundWarningPermission(),
        ),
        Provider<WarningDestination>.value(value: WarningDestination.none),
        Provider<ScareVisibility>.value(value: scareVisibility),
        ChangeNotifierProvider(
          create: (_) => WarningTestResultPreference(InMemoryPreferenceStore()),
        ),
        ChangeNotifierProvider(
          create: (_) => WarningTestOfferDismissal(InMemoryPreferenceStore()),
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

MovieSearch _ownedSearch() {
  final search = MovieSearch();
  addTearDown(search.dispose);
  return search;
}

MovieSelection _ownedSelection() {
  final selection = MovieSelection();
  addTearDown(selection.dispose);
  return selection;
}
