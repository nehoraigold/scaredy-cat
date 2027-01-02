import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/device/animation_limit_keeper.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/composition_root/setting_provider.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

/// The Reduce motion setting and the keeper that acts on it.
abstract final class ReduceMotionProviders {
  static List<SingleChildWidget> build({
    required PreferenceStore preferenceStore,
    required PhoneAnimationLimit animationLimit,
  }) => [
    SettingProvider.of(ReduceMotionPreference.new, store: preferenceStore),
    // Read by nothing: it lives for its side effects and its lifetime.
    Provider(
      lazy: false,
      create: (context) => AnimationLimitKeeper(
        reduceMotion: context.read<ReduceMotionPreference>(),
        limit: animationLimit,
      ),
      dispose: (_, AnimationLimitKeeper keeper) => keeper.dispose(),
    ),
  ];
}
