import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/warnings/warning_test_countdown.dart';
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
  late final _countdown = WarningTestCountdown(now: _now, onTick: _onTick);
  WarningTestStep _step = WarningTestStep.start;
  WarningTestResult _answer = WarningTestResult.notTested;
  bool _isSending = false;
  bool _isDisposed = false;

  WarningTestStep get step => _step;

  int get secondsLeft => _countdown.secondsLeft;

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
    _countdown.start(deadline);
    _setStep(WarningTestStep.waiting);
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

  void _onTick({required bool secondChanged}) {
    if (_visibility.isVisible && _countdown.isWithin(foregroundCancelLead)) {
      unawaited(_stopWaiting(WarningTestStep.appWasOpen));
    } else if (secondChanged) {
      notifyListeners();
    }
  }

  void _onVisibilityChanged() {
    if (_step != WarningTestStep.waiting || !_visibility.isVisible) return;
    if (_countdown.hasPassed) {
      _countdown.stop();
      _setStep(WarningTestStep.question);
    } else {
      unawaited(_stopWaiting(WarningTestStep.cameBackEarly));
    }
  }

  Future<void> _stopWaiting(WarningTestStep next) async {
    if (_step != WarningTestStep.waiting) return;
    _countdown.stop();
    _setStep(next);
    await _sender.cancel();
  }

  void _setStep(WarningTestStep step) {
    _step = step;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_step == WarningTestStep.waiting) unawaited(_sender.cancel());
    _countdown.stop();
    _visibility.dispose();
    super.dispose();
  }
}
