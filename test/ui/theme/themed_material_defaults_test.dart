import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/formatting/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../../fakes/fake_app_use.dart';
import '../../fakes/fake_app_visibility.dart';
import '../../fakes/fake_background_warning_permission.dart';
import '../../fakes/fake_movie_reader.dart';
import '../../fakes/fake_one_shot_timer.dart';
import '../../fakes/fake_playback_clock.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/recording_background_warning_scheduler.dart';
import '../../fakes/recording_haptic_device.dart';
import '../../fakes/recording_jump_scare_alert.dart';
import '../../fakes/recording_screen_wake_lock.dart';
import '../../fakes/recording_tap_feedback.dart';
import '../../fakes/recording_warning_test_sender.dart';
import '../../fakes/test_movie_list_sources.dart';
import 'contrast_ratio.dart';

final _networkMessage = MovieLoadFailureMessage.of(const MovieNetworkFailure());

Widget _themedWidgets() => MaterialApp(
  theme: AppTheme.build(),
  home: Scaffold(
    body: Column(
      children: [
        const Card(child: Text('card')),
        const SearchBar(),
        FilledButton(onPressed: () {}, child: const Text('go')),
      ],
    ),
  ),
);

Material _materialOf(WidgetTester tester, Type widget) => tester.widget(
  find
      .descendant(of: find.byType(widget), matching: find.byType(Material))
      .first,
);

void _expectNoTint(Material material) {
  final tint = material.surfaceTintColor;

  expect(tint == null || tint.a == 0, isTrue, reason: 'tint is $tint');
}

void main() {
  testWidgets('AC-12: Card and SearchBar sit on surface with no tint', (
    tester,
  ) async {
    await tester.pumpWidget(_themedWidgets());
    final card = _materialOf(tester, Card);
    final search = _materialOf(tester, SearchBar);
    final scaffold = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(Scaffold),
            matching: find.byType(Material),
          )
          .first,
    );

    expect(card.color, AppColors.surface);
    expect(search.color, AppColors.surface);
    expect(scaffold.color, AppColors.background);
    _expectNoTint(card);
    _expectNoTint(search);
    _expectNoTint(_materialOf(tester, FilledButton));
  });

  testWidgets('E-3: the error message reaches 4.5:1 on the real theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScaredyCatApp(
        movieListSources: TestMovieListSources.bundled(
          FakeMovieReader.failing(const MovieNetworkFailure()),
        ),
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
      ),
    );
    await tester.pump();

    for (final line in [_networkMessage.title, _networkMessage.detail]) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(line));
      final textColor = paragraph.text.style!.color!;

      expect(
        contrastRatio(textColor, AppColors.background),
        greaterThanOrEqualTo(4.5),
        reason: line,
      );
    }
  });
}
