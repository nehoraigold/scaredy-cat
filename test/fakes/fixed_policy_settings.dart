import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';

import 'in_memory_preference_store.dart';

/// Settings that always expose a hand-built [policy], so a test can show that
/// widgets follow single flags rather than the spoiler-free mode.
class FixedPolicySettings extends ScareVisibilitySettings {
  FixedPolicySettings(this._policy) : super(InMemoryPreferenceStore());

  final ScareVisibilityPolicy _policy;

  @override
  ScareVisibilityPolicy get policy => _policy;
}
