import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/formatting/warnings/warning_lead_time_label.dart';

void main() {
  test('AC-38: options read At scare, then the seconds', () {
    expect(WarningLeadTime.values.map(WarningLeadTimeLabel.option), [
      'At scare',
      '3 s',
      '5 s',
      '10 s',
    ]);
  });

  test('AC-38: summaries read At scare, then the seconds before', () {
    expect(WarningLeadTime.values.map(WarningLeadTimeLabel.summary), [
      'At scare',
      '3 s before',
      '5 s before',
      '10 s before',
    ]);
  });
}
