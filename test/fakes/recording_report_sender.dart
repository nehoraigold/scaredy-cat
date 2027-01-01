import 'dart:async';

import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/report_sender.dart';

import 'report_builder.dart';

/// Records each request and answers [accepts], or while [holdsAnswers] is set
/// waits for [answer]. A set [error] is thrown instead.
class RecordingReportSender implements ReportSender {
  final requests = <List<DiagnosticReport>>[];
  bool accepts = true;
  bool holdsAnswers = false;
  Error? error;
  final _held = <Completer<bool>>[];

  /// The names in every request, oldest first.
  List<List<String>> get sentNames => [
    for (final request in requests) namesOf(request),
  ];

  /// Answers the oldest request still waiting.
  void answer({required bool accepted}) => _held.removeAt(0).complete(accepted);

  @override
  Future<bool> send(List<DiagnosticReport> reports) async {
    requests.add(reports);
    if (error case final error?) throw error;
    if (!holdsAnswers) return accepts;
    final held = Completer<bool>();
    _held.add(held);
    return held.future;
  }
}
