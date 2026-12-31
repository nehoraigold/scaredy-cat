import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/formatting/warnings/scare_filter_label.dart';
import 'package:scaredy_cat/ui/formatting/warnings/warnings_summary.dart';

void main() {
  test('AC-18: All scares shows the lead time only', () {
    expect(
      WarningsSummary.of(WarningLeadTime.threeSeconds, ScareFilter.all),
      '3 s before',
    );
  });

  test('AC-18: Major only adds the filter after the lead time', () {
    expect(
      WarningsSummary.of(WarningLeadTime.threeSeconds, ScareFilter.majorOnly),
      '3 s before · Major only',
    );
    expect(
      WarningsSummary.of(WarningLeadTime.atScare, ScareFilter.majorOnly),
      'At scare · Major only',
    );
  });

  test('each filter has its selector option', () {
    expect(ScareFilter.values.map(ScareFilterLabel.option), [
      'All scares',
      'Major only',
    ]);
  });
}
