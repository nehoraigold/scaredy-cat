import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';
import 'package:scaredy_cat/domain/tap_feedback.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../../fakes/fake_playback_clock.dart';
import '../../fakes/fixed_policy_settings.dart';
import '../../fakes/recording_jump_scare_alert.dart';
import '../../fakes/recording_tap_feedback.dart';

/// [MovieScreen] for [movie] over a hand-built [policy], with the clock and
/// the alerts exposed.
class PolicyMovieHarness {
  PolicyMovieHarness(this.movie, this.policy);

  final Movie movie;
  final ScareVisibilityPolicy policy;
  final clock = FakePlaybackClock();
  final alert = RecordingJumpScareAlert();

  late final MovieSelection _selection;
  late final PlaybackController _playback;

  /// Pumps the screen before the timer starts.
  Future<void> pump(WidgetTester tester) async {
    _selection = MovieSelection();
    _playback = PlaybackController(
      selection: _selection,
      clock: clock,
      alert: alert,
    );
    final settings = FixedPolicySettings(policy);
    addTearDown(() {
      _playback.dispose();
      _selection.dispose();
      settings.dispose();
    });
    await tester.pumpWidget(_app(settings));
  }

  /// Selects the movie, starts the timer and moves it to [elapsed].
  Future<void> startAt(WidgetTester tester, Duration elapsed) async {
    _selection.select(movie);
    _playback.start();
    clock.tickAt(elapsed);
    await tester.pumpAndSettle();
  }

  Widget _app(ScareVisibilitySettings settings) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: _selection),
      ChangeNotifierProvider.value(value: _playback),
      ChangeNotifierProvider.value(value: settings),
      Provider<TapFeedback>.value(value: RecordingTapFeedback()),
    ],
    child: MaterialApp(theme: AppTheme.build(), home: MovieScreen(movie)),
  );
}
