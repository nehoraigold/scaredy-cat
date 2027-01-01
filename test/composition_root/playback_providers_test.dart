import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/composition_root/playback_providers.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/app_shell.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/fake_ports.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_missed_warning_reporter.dart';
import '../fakes/recording_tap_feedback.dart';
import '../ui/app_harness.dart';

PlaybackController _readPlayback(WidgetTester tester) =>
    tester.element(find.byType(AppShell)).read<PlaybackController>();

void main() {
  testWidgets('AC-25: the app provides a controller whose lead follows the '
      'Settings preference', (tester) async {
    await AppHarness(const []).pump(tester);
    final playback = _readPlayback(tester);
    final preference = tester
        .element(find.byType(AppShell))
        .read<WarningLeadTimePreference>();

    await preference.chooseLeadTime(WarningLeadTime.tenSeconds);

    expect(playback.leadTime, WarningLeadTime.tenSeconds.duration);
  });

  testWidgets('the controller filter follows the Settings preference', (
    tester,
  ) async {
    await AppHarness(const []).pump(tester);
    final playback = _readPlayback(tester);
    final preference = tester
        .element(find.byType(AppShell))
        .read<ScareFilterPreference>();

    await preference.chooseFilter(ScareFilter.majorOnly);

    expect(playback.scareFilter, ScareFilter.majorOnly);
  });

  testWidgets('AC-26: builds below the preference and disposes the '
      'controller with the provider', (tester) async {
    final clock = FakePlaybackClock();
    late PlaybackController playback;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MovieSelection()),
          ChangeNotifierProvider(
            create: (_) => WarningLeadTimePreference(InMemoryPreferenceStore()),
          ),
          ChangeNotifierProvider(
            create: (_) => ScareFilterPreference(InMemoryPreferenceStore()),
          ),
          ...PlaybackProviders.build(
            timers: FakePorts.playbackTimers(createClock: () => clock),
            alert: RecordingJumpScareAlert(),
            tapFeedback: RecordingTapFeedback(),
            createAppUse: FakeAppUse.new,
            missedWarnings: RecordingMissedWarningReporter(),
          ),
        ],
        child: Builder(
          builder: (context) {
            playback = context.read<PlaybackController>();
            return const SizedBox();
          },
        ),
      ),
    );
    expect(playback.leadTime, WarningLeadTime.standard.duration);

    await tester.pumpWidget(const SizedBox());

    expect(clock.isDisposed, isTrue);
  });
}
