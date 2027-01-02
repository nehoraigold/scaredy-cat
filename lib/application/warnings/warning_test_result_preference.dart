import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_recorder.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

/// The last background warning test's answer. No value, an unknown name or
/// a failed read means not tested.
final class WarningTestResultPreference extends StoredChoice<String>
    implements WarningTestResultRecorder {
  WarningTestResultPreference(super.store)
    : super(key: key, format: PreferenceFormat.text);

  static const String key = 'warning_test_result';

  WarningTestResult get result =>
      WarningTestResult.values.asNameMap()[choice] ??
      WarningTestResult.notTested;

  @override
  Future<void> recordResult(WarningTestResult result) =>
      choose(value: result.name);
}
