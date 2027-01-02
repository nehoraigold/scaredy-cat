import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';

enum AnimationLimitCall { apply, lift }

/// Records each call in order.
class RecordingPhoneAnimationLimit implements PhoneAnimationLimit {
  final calls = <AnimationLimitCall>[];

  @override
  void apply() => calls.add(AnimationLimitCall.apply);

  @override
  void lift() => calls.add(AnimationLimitCall.lift);
}
