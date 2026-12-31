import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';
import 'package:scaredy_cat/ui/formatting/warnings/scare_filter_label.dart';
import 'package:scaredy_cat/ui/formatting/warnings/warning_lead_time_label.dart';

/// The Warnings menu row's summary: the lead time, then the scare filter
/// when it isn't All scares, such as "3 s before · Major only".
abstract final class WarningsSummary {
  static String of(WarningLeadTime lead, ScareFilter filter) {
    final leadSummary = WarningLeadTimeLabel.summary(lead);
    return switch (filter) {
      ScareFilter.all => leadSummary,
      ScareFilter.majorOnly =>
        '$leadSummary${DetailSeparator.visible}${ScareFilterLabel.majorOnly}',
    };
  }
}
