import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

void main() {
  test('the choices are at the scare, 3 s, 5 s and 10 s, in order', () {
    expect(WarningLeadTime.values.map((lead) => lead.duration.inSeconds), [
      0,
      3,
      5,
      10,
    ]);
  });

  test('the default is 3 s', () {
    expect(WarningLeadTime.standard, WarningLeadTime.threeSeconds);
  });

  test('fromSeconds finds each choice by its whole seconds', () {
    for (final lead in WarningLeadTime.values) {
      expect(WarningLeadTime.fromSeconds(lead.duration.inSeconds), lead);
    }
  });

  test('fromSeconds is null for null and for any other value', () {
    expect(WarningLeadTime.fromSeconds(null), isNull);
    expect(WarningLeadTime.fromSeconds(7), isNull);
    expect(WarningLeadTime.fromSeconds(-3), isNull);
  });
}
