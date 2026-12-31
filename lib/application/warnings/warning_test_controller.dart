import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/application/warnings/warning_test_step.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_deadline.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

/// Runs one visit's background warning test: send it, count down by the wall
/// clock, stop it if the viewer is still looking, then save their answer.
class WarningTestController extends ChangeNotifier {
  WarningTestController({
    required this._sender,
    required this._visibility,
    required this._result,
    required this._saveStatus,
    this._now = DateTime.now,
  }) {
    _visibility.onChanged = _onVisibilityChanged;
  }

  static const delay = Duration(seconds: 10);

  /// The plugin sends whole seconds, so an open app stops this early.
  static const foregroundCancelLead = Duration(seconds: 2);
  static const _tick = Duration(seconds: 1);
  static const _sendableSteps = {
    WarningTestStep.start,
    WarningTestStep.notFelt,
    WarningTestStep.appWasOpen,
    WarningTestStep.cameBackEarly,
    WarningTestStep.sendFailed,
  };

  final WarningTestSender _sender;
  final AppVisibility _visibility;
  final WarningTestResultPreference _result;
  final SettingsSaveStatus _saveStatus;
  final DateTime Function() _now;
  WarningTestStep _step = WarningTestStep.start;
  WarningTestDeadline? _deadline;
  Timer? _ticker;
  int _secondsLeft = 0;
  WarningTestResult _answer = WarningTestResult.notTested;
  bool _isSending = false;
  bool _isDisposed = false;

  WarningTestStep get step => _step;

  int get secondsLeft => _step == WarningTestStep.waiting ? _secondsLeft : 0;

  /// The answer given this visit, which a failed save never reverts.
  WarningTestResult get givenAnswer => _answer;

  /// Sends a test due [delay] from now, unless one is sending or under way.
  Future<void> send() async {
    if (_isSending || !_sendableSteps.contains(_step)) return;
    _isSending = true;
    final deadline = WarningTestDeadline(_now().add(delay));
    try {
      await _sender.sendAt(deadline.dueAt);
    } on WarningTestFailure {
      _isSending = false;
      if (!_isDisposed) _setStep(WarningTestStep.sendFailed);
      return;
    }
    _isSending = false;
    if (_isDisposed) return _sender.cancel();
    _startWaiting(deadline);
  }

  /// Stops a waiting test and goes back to the start.
  Future<void> cancel() => _stopWaiting(WarningTestStep.start);

  /// Records what the viewer felt. Ignored unless the test is asking.
  Future<void> answer(WarningTestResult result) async {
    if (_step != WarningTestStep.question) return;
    if (result == WarningTestResult.notTested) return;
    _answer = result;
    _setStep(
      result == WarningTestResult.notFelt
          ? WarningTestStep.notFelt
          : WarningTestStep.felt,
    );
    await _saveStatus.save(() => _result.recordResult(result));
  }

  void _startWaiting(WarningTestDeadline deadline) {
    _deadline = deadline;
    _secondsLeft = deadline.secondsLeft(_now());
    _ticker = Timer.periodic(_tick, (_) => _onTick());
    _setStep(WarningTestStep.waiting);
  }

  // Reads the wall clock on every tick, never counting ticks, because iOS
  // suspends timers while the app is hidden.
  void _onTick() {
    final now = _now();
    final deadline = _deadline!;
    if (_visibility.isVisible && deadline.isWithin(foregroundCancelLead, now)) {
      unawaited(_stopWaiting(WarningTestStep.appWasOpen));
      return;
    }
    final secondsLeft = deadline.secondsLeft(now);
    if (secondsLeft == _secondsLeft) return;
    _secondsLeft = secondsLeft;
    notifyListeners();
  }

  void _onVisibilityChanged() {
    if (_step != WarningTestStep.waiting || !_visibility.isVisible) return;
    if (_deadline!.hasPassed(_now())) {
      _endWaiting();
      _setStep(WarningTestStep.question);
    } else {
      unawaited(_stopWaiting(WarningTestStep.cameBackEarly));
    }
  }

  Future<void> _stopWaiting(WarningTestStep next) async {
    if (_step != WarningTestStep.waiting) return;
    _endWaiting();
    _setStep(next);
    await _sender.cancel();
  }

  void _endWaiting() {
    _ticker?.cancel();
    _ticker = null;
    _deadline = null;
  }

  void _setStep(WarningTestStep step) {
    _step = step;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_step == WarningTestStep.waiting) unawaited(_sender.cancel());
    _endWaiting();
    _visibility.dispose();
    super.dispose();
  }
}
