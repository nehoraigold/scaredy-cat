import 'package:scaredy_cat/data/diagnostics/diagnostic_report_codec.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

/// [ReportStore] as one JSON string in the [PreferenceStore].
class PreferenceReportStore implements ReportStore {
  const PreferenceReportStore(this._preferences);

  static const key = 'unsent_crash_reports';
  static const _codec = DiagnosticReportCodec();

  final PreferenceStore _preferences;

  @override
  Future<List<DiagnosticReport>> read() async {
    try {
      final text = await _preferences.readString(key);
      return text == null ? const [] : _codec.decode(text);
    } on PreferenceReadFailure {
      return const [];
    }
  }

  @override
  Future<void> write(List<DiagnosticReport> reports) async {
    try {
      await (reports.isEmpty
          ? _preferences.remove(key)
          : _preferences.writeString(key, value: _codec.encode(reports)));
    } on PreferenceWriteFailure {
      return;
    }
  }
}
