import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

/// How early the user wants each warning, saved as whole seconds. An unknown
/// stored value or a failed read means [WarningLeadTime.standard].
final class WarningLeadTimePreference extends StoredChoice<int>
    implements ValueListenable<Duration> {
  WarningLeadTimePreference(super.store)
    : super(key: key, format: PreferenceFormat.wholeNumber);

  static const String key = 'warning_lead_seconds';

  WarningLeadTime get leadTime =>
      WarningLeadTime.fromSeconds(choice) ?? WarningLeadTime.standard;

  @override
  Duration get value => leadTime.duration;

  /// Stores the seconds even for the default, so a later change of the
  /// default leaves a choice the user made alone.
  Future<void> chooseLeadTime(WarningLeadTime lead) =>
      choose(value: lead.duration.inSeconds);
}
