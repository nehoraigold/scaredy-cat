import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

/// The words for a [WarningLeadTime], built from its seconds so a new choice
/// needs no new text.
abstract final class WarningLeadTimeLabel {
  static const atScare = 'At scare';

  /// The selector's option, such as "3 s".
  static String option(WarningLeadTime lead) =>
      _isAtScare(lead) ? atScare : '${lead.duration.inSeconds} s';

  /// The Warnings menu row's summary, such as "3 s before".
  static String summary(WarningLeadTime lead) =>
      _isAtScare(lead) ? atScare : '${option(lead)} before';

  static bool _isAtScare(WarningLeadTime lead) =>
      lead.duration == Duration.zero;
}
