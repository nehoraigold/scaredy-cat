import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/warnings_harness.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

/// A minor scare first, so the countdown visibly skips it to the major one.
final _movie = buildMovie(
  title: 'The Haunting',
  jumpScares: [
    scareOfTypeAt(seconds(30), JumpScareType.minor),
    JumpScare(
      time: seconds(65),
      description: goldenScareDescription,
      type: JumpScareType.major,
    ),
  ],
  runtime: seconds(90),
);

/// Plays [_movie] under Major only to 23 s, which reads 00:42.
Future<void> _playMajorOnly(WidgetTester tester, {double textScale = 1}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = AppHarness([_movie]);
  await app.preferenceStore.writeBool(ScareFilterPreference.key, value: true);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);
  app.clock.tickAt(seconds(23));
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#249 AC-21: Warnings with Major only selected',
    goldenFile: 'goldens/warnings_major_only.png',
    pumpState: (tester) => pumpWarnings(tester, majorOnly: true),
  );

  testGolden(
    '#249 AC-21: the Settings menu summarises Major only',
    goldenFile: 'goldens/settings_menu_major_only.png',
    pumpState: (tester) => pumpWarningsMenu(tester, majorOnly: true),
  );

  testGolden(
    '#249 AC-21: the timer counting to the next major scare',
    goldenFile: 'goldens/movie_screen_playing_major.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: _playMajorOnly,
  );

  testGolden(
    '#249 AC-21: the timer counting to the next major scare at 2x text',
    goldenFile: 'goldens/movie_screen_playing_major_2x.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playMajorOnly(tester, textScale: 2),
  );
}
