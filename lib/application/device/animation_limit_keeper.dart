import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';

/// Lifts the phone's animation limit exactly while the Reduce motion choice
/// is Off.
class AnimationLimitKeeper {
  AnimationLimitKeeper({required this._reduceMotion, required this._limit}) {
    _reduceMotion.addListener(_update);
    _update();
  }

  /// Null is Auto, which follows the phone.
  final ValueListenable<bool?> _reduceMotion;
  final PhoneAnimationLimit _limit;

  void _update() =>
      _reduceMotion.value == false ? _limit.lift() : _limit.apply();

  void dispose() => _reduceMotion.removeListener(_update);
}
