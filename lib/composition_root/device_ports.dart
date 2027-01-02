import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';
import 'package:scaredy_cat/domain/device/screen_wake_lock.dart';

/// Whether the app is seen and used on this device, its hold on the screen,
/// and the phone's limit on its animations.
final class DevicePorts {
  const DevicePorts({
    required this.createAppVisibility,
    required this.createAppUse,
    required this.screenWakeLock,
    required this.animationLimit,
  });

  /// A factory rather than an instance: each of its users disposes its own,
  /// so a remounted app must hand them fresh ones.
  final AppVisibility Function() createAppVisibility;

  /// A factory, like [createAppVisibility].
  final AppUse Function() createAppUse;
  final ScreenWakeLock screenWakeLock;
  final PhoneAnimationLimit animationLimit;
}
