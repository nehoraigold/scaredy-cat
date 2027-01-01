import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/diagnostics/diagnostic_report_codec.dart';
import 'package:scaredy_cat/data/diagnostics/diagnostics_api_v1.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/report_sender.dart';

/// Posts reports to the backend.
class HttpReportSender implements ReportSender {
  HttpReportSender({required this._client, required Uri baseUri})
    : _uri = baseUri.resolve(DiagnosticsApiV1.path);

  static const timeout = Duration(seconds: 15);
  static const _headers = {'Content-Type': 'application/json; charset=utf-8'};
  static const _codec = DiagnosticReportCodec();

  /// The backend would refuse the same reports again: bad request, content
  /// too large, unprocessable content.
  static const _refusedForGood = {400, 413, 422};

  final http.Client _client;
  final Uri _uri;

  // Catches Exception only: an Error is a programming bug and must surface.
  @override
  Future<bool> send(List<DiagnosticReport> reports) async {
    try {
      final response = await _client
          .post(_uri, headers: _headers, body: _codec.encode(reports))
          .timeout(timeout);
      return _isSettled(response.statusCode);
    } on Exception {
      return false;
    }
  }

  static bool _isSettled(int status) =>
      status ~/ 100 == 2 || _refusedForGood.contains(status);
}
