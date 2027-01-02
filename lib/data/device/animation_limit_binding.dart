import 'package:flutter/semantics.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';

/// Flutter asks the binding whether the phone removes animations each time an
/// animation starts, so the answer here decides every animation's length. A
/// mixin, so tests can put it on their own binding.
mixin AnimationLimitBinding on SemanticsBinding implements PhoneAnimationLimit {
  bool _isLifted = false;

  @override
  bool get disableAnimations => !_isLifted && super.disableAnimations;

  @override
  void apply() => _isLifted = false;

  @override
  void lift() => _isLifted = true;
}
