import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/report_delivery.dart';
import 'package:scaredy_cat/application/diagnostics/settings_usage.dart';
import 'package:scaredy_cat/application/diagnostics/timer_usage.dart';
import 'package:scaredy_cat/application/diagnostics/usage_queue.dart';
import 'package:scaredy_cat/application/diagnostics/usage_recorder.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_report_builder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

import '../fakes/earlier_run.dart';
import '../fakes/fake_app_visibility.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_report_sender.dart';
import '../fakes/report_builder.dart';
import 'playback_drag_rig.dart';

/// The name of [UsageRig.changeSetting]'s event.
const settingEvent = KeepScreenOnPreference.key;

/// One run of the app's usage data over [store], with the real timer and one
/// real setting, and everything else real but the backend and the phone.
/// [queueStore] keeps the events instead when it's given.
class UsageRig {
  UsageRig(this.store, {Movie? movie, PreferenceStore? queueStore})
    : timer = PlaybackDragRig.of(movie),
      preference = UsageDataPreference(store),
      _setting = KeepScreenOnPreference(store),
      _queueStore = queueStore ?? store {
    _recorder = UsageRecorder(
      sources: [
        TimerUsage(playback),
        SettingsUsage([_setting]),
      ],
      isOn: preference,
      choiceLoaded: preference.load(),
      reports: const UsageReportBuilder(
        platform: 'android',
        build: BuildInfo.unknown,
      ),
      queue: queue,
    );
    _delivery = ReportDelivery(
      queue: queue,
      sender: sender,
      playback: playback,
      visibility: visibility,
    );
    addTearDown(close);
  }

  /// A run whose saved choice, on unless [store] says otherwise, and events
  /// are already read.
  static Future<UsageRig> started({
    PreferenceStore? store,
    Movie? movie,
    PreferenceStore? queueStore,
  }) async {
    final rig = UsageRig(
      store ?? InMemoryPreferenceStore(usageLeftByEarlierRun(const [])),
      movie: movie,
      queueStore: queueStore,
    );
    await pumpEventQueue();
    return rig;
  }

  /// [started] with no connection, so that every event stays queued.
  static Future<UsageRig> offline({Movie? movie}) async {
    final rig = await started(movie: movie);
    rig.sender.accepts = false;
    return rig;
  }

  final PreferenceStore store;
  final PreferenceStore _queueStore;
  final PlaybackDragRig timer;
  final UsageDataPreference preference;
  final KeepScreenOnPreference _setting;
  final sender = RecordingReportSender();
  final visibility = FakeAppVisibility();
  late final _reports = PreferenceReportStore(
    _queueStore,
    key: PreferenceReportStore.usageKey,
  );
  late final queue = UsageQueue(_reports);
  late final UsageRecorder _recorder;
  late final ReportDelivery _delivery;
  bool _isClosed = false;

  PlaybackController get playback => timer.playback;
  PlaybackDragController get drags => timer.drags;

  /// The names of the events that wait, oldest first.
  List<String> get queued => namesOf(queue.unsent);

  /// Starts [movie] as Watch Movie does.
  void watch(Movie movie) {
    timer.rig.selection.value = movie;
    playback.start();
  }

  /// Changes the setting once, which is one [settingEvent].
  Future<void> changeSetting() async {
    await _setting.choose(value: !_setting.isOn);
    await pumpEventQueue();
  }

  /// Flips the switch and waits for the save and what follows.
  Future<void> turn({required bool on}) async {
    await preference.choose(value: on);
    await pumpEventQueue();
  }

  /// The names of the events saved on the phone.
  Future<List<String>> saved() async => namesOf(await _reports.read());

  /// Ends this run, as closing the app does.
  void close() {
    if (_isClosed) return;
    _isClosed = true;
    _delivery.dispose();
    _recorder.dispose();
  }
}
