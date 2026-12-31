import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/playback_status_source.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';
import 'package:scaredy_cat/domain/device/screen_wake_lock.dart';

/// Keeps the screen on exactly while Keep screen on is on, the app is visible
/// and the movie is playing.
class ScreenWakeKeeper {
  ScreenWakeKeeper({
    required this._playback,
    required this._preference,
    required this._wakeLock,
    required this._visibility,
  }) {
    _playback.addListener(_update);
    _preference.addListener(_update);
    _visibility.onChanged = _update;
    _update();
  }

  final PlaybackStatusSource _playback;
  final KeepScreenOnPreference _preference;
  final ScreenWakeLock _wakeLock;
  final AppVisibility _visibility;

  bool _isHeld = false;
  bool _isDisposed = false;

  bool get _shouldHold =>
      _preference.isOn &&
      _visibility.isVisible &&
      _playback.status == PlaybackStatus.playing;

  // Playback notifies every second, so the port hears only real changes.
  void _update() {
    final shouldHold = _shouldHold;
    if (shouldHold == _isHeld) return;
    _isHeld = shouldHold;
    shouldHold ? _wakeLock.keepScreenOn() : _wakeLock.allowScreenSleep();
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _playback.removeListener(_update);
    _preference.removeListener(_update);
    _visibility.dispose();
    if (_isHeld) _wakeLock.allowScreenSleep();
    _isHeld = false;
  }
}
