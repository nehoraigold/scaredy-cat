import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';

/// Lifts the phone's animation limit exactly while the Reduce motion choice
/// is Off.
class AnimationLimitKeeper {
  AnimationLimitKeeper({required this._preference, required this._limit}) {
    _preference.addListener(_update);
    _update();
  }

  final ReduceMotionPreference _preference;
  final PhoneAnimationLimit _limit;

  void _update() =>
      _preference.choice == false ? _limit.lift() : _limit.apply();

  void dispose() => _preference.removeListener(_update);
}
