import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import 'in_memory_preference_store.dart';
import 'mock_backend.dart';

/// Everything the phone saves and sends about [report].
Future<String> savedAndSent(DiagnosticReport report) async {
  final preferences = InMemoryPreferenceStore();
  await PreferenceReportStore(preferences).write([report]);
  late final http.Request request;
  await HttpReportSender(
    client: MockClient((sent) async {
      request = sent;
      return http.Response('', 202);
    }),
    baseUri: MockBackend.baseUri,
  ).send([report]);
  final saved = await preferences.readString(PreferenceReportStore.key);
  return '$saved ${request.url} ${request.headers} ${request.body}';
}
