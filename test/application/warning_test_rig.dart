import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/warnings/warning_test_controller.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_warning_test_sender.dart';

/// A [WarningTestController] over fakes, on fake_async time. The wall clock
/// follows fake time, plus whatever the test lets pass with [sleep].
class WarningTestRig {
  WarningTestRig(this.async, {PreferenceStore? store})
    : store = store ?? InMemoryPreferenceStore() {
    result = WarningTestResultPreference(this.store);
    controller = WarningTestController(
      sender: sender,
      visibility: visibility,
      result: result,
      saveStatus: saveStatus,
      now: now,
    );
    controller.addListener(() => notifications++);
  }

  static final start = DateTime.utc(2026, 12, 29, 20);

  /// When a test sent at [start] is due.
  static final dueAt = start.add(WarningTestController.delay);

  final FakeAsync async;
  final PreferenceStore store;
  final sender = RecordingWarningTestSender();
  final visibility = FakeAppVisibility();
  final saveStatus = SettingsSaveStatus();
  late final WarningTestResultPreference result;
  late final WarningTestController controller;
  int notifications = 0;
  Duration _slept = Duration.zero;

  DateTime now() => async.getClock(start).now().add(_slept);

  /// Moves the wall clock without firing timers, as a suspended app sees.
  void sleep(Duration duration) => _slept += duration;

  void elapse(Duration duration) => async.elapse(duration);

  /// Sends and lets the send finish.
  void send() {
    unawaited(controller.send());
    async.flushMicrotasks();
  }

  /// Sends at [start], hides the app, and lets [after] pass on the clock.
  void sendAndHide({Duration after = Duration.zero}) {
    send();
    visibility.hide();
    elapse(after);
  }
}
