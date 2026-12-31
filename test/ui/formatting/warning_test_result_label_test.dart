import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/ui/formatting/warnings/warning_test_result_label.dart';

void main() {
  test('AC-5: every result has its words', () {
    expect(
      {
        for (final result in WarningTestResult.values)
          result: WarningTestResultLabel.of(result),
      },
      {
        WarningTestResult.notTested: 'Not tested yet',
        WarningTestResult.feltOnPhone: 'Felt on your phone',
        WarningTestResult.feltOnWatch: 'Felt on your watch',
        WarningTestResult.notFelt: 'Not felt',
      },
    );
  });
}
