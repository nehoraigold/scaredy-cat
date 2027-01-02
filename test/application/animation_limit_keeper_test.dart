import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/device/animation_limit_keeper.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_phone_animation_limit.dart';

const _apply = AnimationLimitCall.apply;
const _lift = AnimationLimitCall.lift;

void main() {
  for (final (choice, expected) in [
    (null, _apply),
    (true, _apply),
    (false, _lift),
  ]) {
    test('#555 AC-19: created with the choice at $choice, it makes one '
        '${expected.name} call', () async {
      final preference = ReduceMotionPreference(InMemoryPreferenceStore());
      addTearDown(preference.dispose);
      await preference.choose(value: choice);
      final limit = RecordingPhoneAnimationLimit();

      final keeper = AnimationLimitKeeper(
        reduceMotion: preference,
        limit: limit,
      );
      addTearDown(keeper.dispose);

      expect(limit.calls, [expected]);
    });
  }

  test('#555 AC-19: each change makes the matching call, and none after '
      'dispose', () async {
    final preference = ReduceMotionPreference(InMemoryPreferenceStore());
    addTearDown(preference.dispose);
    final limit = RecordingPhoneAnimationLimit();
    final keeper = AnimationLimitKeeper(reduceMotion: preference, limit: limit);
    limit.calls.clear();

    for (final choice in [false, true, false, null]) {
      await preference.choose(value: choice);
    }
    expect(limit.calls, [_lift, _apply, _lift, _apply]);

    keeper.dispose();
    await preference.choose(value: false);
    expect(limit.calls, hasLength(4));
  });
}
