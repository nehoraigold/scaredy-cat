import 'package:scaredy_cat/application/storage/latest_save.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/report_store.dart';

/// The reports not sent yet, in memory and in the [ReportStore]. It holds
/// only what may be sent, so whoever adds reports checks the setting first.
class ReportQueue {
  ReportQueue(this._store);

  static const maxReports = 20;

  final ReportStore _store;
  final _save = LatestSave();
  List<DiagnosticReport> _unsent = const [];
  void Function()? _onNewReports;

  /// Whether memory has replaced whatever an earlier run saved.
  bool _isCurrent = false;

  List<DiagnosticReport> get unsent => List.unmodifiable(_unsent);

  /// Called when there is something new to send. It isn't a ChangeNotifier,
  /// because an error raised during a build adds a report, and a provider
  /// can't pass on a change while widgets build.
  set onNewReports(void Function() listener) => _onNewReports = listener;

  /// Brings back what an earlier run didn't send. Call it before [add]. A
  /// [clear] before or during it wins.
  Future<void> load() async {
    if (_isCurrent) return;
    final saved = await _store.read();
    if (_isCurrent) return;
    _isCurrent = true;
    if (saved.isEmpty) return;
    _unsent = saved.take(maxReports).toList();
    _onNewReports?.call();
  }

  /// Ignores a failure that already waits. A full queue drops [report],
  /// because the first errors are usually the cause of the later ones.
  void add(DiagnosticReport report) {
    final isWaiting = _unsent.any((r) => r.signature == report.signature);
    if (isWaiting || _unsent.length >= maxReports) return;
    _replaceWith([..._unsent, report]);
    _onNewReports?.call();
  }

  /// Removes exactly the reports in [sent], not later ones of the same
  /// failures.
  void remove(List<DiagnosticReport> sent) {
    final rest = _unsent.where((report) => !sent.contains(report)).toList();
    if (rest.length != _unsent.length) _replaceWith(rest);
  }

  /// Deletes every report, on the device too.
  void clear() => _replaceWith(const []);

  void _replaceWith(List<DiagnosticReport> reports) {
    _isCurrent = true;
    _unsent = reports;
    _save.request(() => _store.write(reports));
  }
}
