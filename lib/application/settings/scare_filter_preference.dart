import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

/// Which jump scares the user wants warnings for, saved as whether they chose
/// Major only. No value, an unknown value or a failed read means
/// [ScareFilter.standard].
final class ScareFilterPreference extends StoredChoice<bool>
    implements ValueListenable<ScareFilter> {
  ScareFilterPreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'warn_major_only';

  @override
  ScareFilter get value =>
      choice == true ? ScareFilter.majorOnly : ScareFilter.standard;

  /// Stores `false` for All scares too, so a later change of the default
  /// leaves a choice the user made alone.
  Future<void> chooseFilter(ScareFilter filter) =>
      choose(value: filter == ScareFilter.majorOnly);
}
