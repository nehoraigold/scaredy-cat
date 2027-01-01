import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/data/platform_errors/platform_failure_details.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/mock_backend.dart';

const _secrets = ['The Haunting', 'tmdb-11', '00:42:17'];
final _secretText = _secrets.join(' ');

const _builder = ErrorReportBuilder(
  platform: 'android',
  build: BuildInfo.unknown,
);

/// Errors that quote [_secretText], by the type they are reported as.
final _errors = <String, Object>{
  'FormatException': FormatException(_secretText, _secretText, 3),
  'PlatformException': PlatformException(
    code: _secretText,
    message: _secretText,
    details: _secretText,
  ),
  'String': _secretText,
  '_AssertionError': _failedAssertion(),
};

Object _failedAssertion() {
  try {
    assert(_secretText.isEmpty, _secretText);
  } on AssertionError catch (error) {
    return error;
  }
  throw StateError('Assertions are off');
}

FlutterErrorDetails _quoting(Object error) => FlutterErrorDetails(
  exception: error,
  // On the web a stack starts with the message.
  stack: StackTrace.fromString('Error: $_secretText\n$_secretText'),
  context: ErrorDescription('while showing $_secretText'),
  informationCollector: () => [ErrorDescription(_secretText)],
);

/// Everything the phone saves and sends about [report].
Future<String> _savedAndSent(DiagnosticReport report) async {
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

Future<void> _expectOnlyType(DiagnosticReport report, String type) async {
  expect(report.name, type);
  final text = await _savedAndSent(report);
  expect(text, contains(type));
  for (final secret in _secrets) {
    expect(text, isNot(contains(secret)));
  }
}

void main() {
  for (final MapEntry(key: type, value: error) in _errors.entries) {
    test('#543 AC-10: a reported $type gives away only its type', () async {
      await _expectOnlyType(_builder.reported(_quoting(error)), type);
    });

    test('#543 AC-10: an uncaught $type gives away only its type', () async {
      final stack = StackTrace.fromString(_secretText);

      await _expectOnlyType(_builder.uncaught(error, stack), type);
    });

    test('#543 AC-10: a $type the app reports itself gives away only its type '
        'and what the code says', () async {
      final report = _builder.reported(
        PlatformFailureDetails(
          exception: error,
          stack: StackTrace.fromString(_secretText),
          library: 'session storage',
          action: 'reading the saved session',
          isWarningFailure: false,
        ),
      );

      await _expectOnlyType(report, type);
    });
  }
}
