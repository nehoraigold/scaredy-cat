import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

/// The words for the last background warning test's result, as the Test
/// background warning row's second line: the only place that knows them.
abstract final class WarningTestResultLabel {
  static String of(WarningTestResult result) => switch (result) {
    WarningTestResult.notTested => 'Not tested yet',
    WarningTestResult.feltOnPhone => 'Felt on your phone',
    WarningTestResult.feltOnWatch => 'Felt on your watch',
    WarningTestResult.notFelt => 'Not felt',
  };
}
