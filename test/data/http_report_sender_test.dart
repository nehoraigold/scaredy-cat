import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';

import '../fakes/mock_backend.dart';
import '../fakes/report_builder.dart';
import '../fakes/report_capture.dart';

HttpReportSender _sender(MockClientHandler handler, {Uri? base}) =>
    HttpReportSender(
      client: MockClient(handler),
      baseUri: base ?? MockBackend.baseUri,
    );

Future<bool> _sendAnswered(int status) =>
    _sender((_) async => http.Response('ignored', status))
        .send([buildReport()]);

void main() {
  for (final (base, url) in [
    ('https://api.example.com/', 'https://api.example.com/v1/diagnostics'),
    ('https://example.com/api/', 'https://example.com/api/v1/diagnostics'),
  ]) {
    test('#543 AC-15: reports are posted as JSON to $url', () async {
      late final http.Request request;
      final sender = _sender((sent) async {
        request = sent;
        return http.Response('', 202);
      }, base: Uri.parse(base));

      await sender.send(differentReports(2));

      expect(request.method, 'POST');
      expect(request.url.toString(), url);
      expect(
        request.headers['content-type'],
        'application/json; charset=utf-8',
      );
      final body = jsonDecode(utf8.decode(request.bodyBytes));
      expect(body, {'reports': hasLength(2)});
    });
  }

  for (final status in [200, 202, 204, 400, 413, 422]) {
    test('#543 AC-35: a $status settles the reports', () async {
      expect(await _sendAnswered(status), isTrue);
    });
  }

  for (final status in [301, 401, 404, 429, 500, 503]) {
    test('#543 AC-35: a $status keeps the reports for later', () async {
      expect(await _sendAnswered(status), isFalse);
    });
  }

  test('#543 AC-35: a lost connection keeps the reports and reports '
      'nothing', () async {
    final reported = captureReports();
    final sender = _sender((_) => throw http.ClientException('offline'));

    expect(await sender.send([buildReport()]), isFalse);
    expect(reported, isEmpty);
  });

  test('#543 AC-35: no answer in 15 seconds keeps the reports', () {
    fakeAsync((async) {
      bool? isSettled;
      final sender = _sender((_) => Completer<http.Response>().future);
      unawaited(
        sender.send([buildReport()]).then((value) => isSettled = value),
      );

      async.elapse(const Duration(seconds: 14));
      expect(isSettled, isNull);
      async.elapse(const Duration(seconds: 1));

      expect(isSettled, isFalse);
    });
  });
}
