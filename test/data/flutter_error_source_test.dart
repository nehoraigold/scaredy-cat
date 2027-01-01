import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/data/diagnostics/flutter_error_source.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import '../fakes/report_builder.dart';
import '../fakes/report_capture.dart';

const _builder = ErrorReportBuilder(
  platform: 'android',
  build: BuildInfo.unknown,
);

void _useUncaughtHandler(ErrorCallback? handler) {
  final original = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = handler;
  addTearDown(() => PlatformDispatcher.instance.onError = original);
}

bool _raiseUncaught(Object error) =>
    PlatformDispatcher.instance.onError!(error, StackTrace.current);

void main() {
  late List<FlutterErrorDetails> earlier;
  late List<DiagnosticReport> reports;

  FlutterErrorSource listen() {
    final source = FlutterErrorSource(_builder)..onReport = reports.add;
    addTearDown(source.dispose);
    return source;
  }

  setUp(() {
    earlier = captureReports();
    reports = [];
  });

  test('#543 AC-1: an earlier handler gets the same details first', () {
    final order = <String>[];
    FlutterError.onError = (details) {
      earlier.add(details);
      order.add('earlier');
    };
    listen().onReport = (_) => order.add('report');
    final details = FlutterErrorDetails(exception: StateError('a bug'));

    FlutterError.reportError(details);

    expect(earlier.single, same(details));
    expect(order, ['earlier', 'report']);
  });

  for (final handled in [true, false]) {
    test('#543 AC-2: an uncaught error is reported, and the earlier handler\'s '
        '$handled is returned', () {
      final seen = <Object>[];
      _useUncaughtHandler((error, _) {
        seen.add(error);
        return handled;
      });
      listen();
      final error = StateError('a bug');

      expect(_raiseUncaught(error), handled);

      expect(seen, [same(error)]);
      expect(namesOf(reports), ['StateError']);
      expect(reports.single.frames, isNotEmpty);
    });
  }

  test('#543 AC-2: with no earlier handler an uncaught error stays '
      'unhandled', () {
    _useUncaughtHandler(null);
    listen();

    expect(_raiseUncaught(StateError('a bug')), isFalse);
    expect(namesOf(reports), ['StateError']);
  });

  test('#543 AC-4: silent details are not reported', () {
    listen();

    FlutterError.reportError(
      FlutterErrorDetails(exception: StateError('a bug'), silent: true),
    );

    expect(earlier, hasLength(1));
    expect(reports, isEmpty);
  });

  test('#543 AC-5: disposing restores both earlier handlers', () {
    _useUncaughtHandler((_, _) => true);
    final onError = FlutterError.onError;
    final onUncaught = PlatformDispatcher.instance.onError;

    listen().dispose();

    expect(FlutterError.onError, onError);
    expect(PlatformDispatcher.instance.onError, onUncaught);
  });

  test('#543 AC-5: disposing keeps handlers set later, and reports nothing '
      'through them', () {
    _useUncaughtHandler(null);
    final source = listen();
    final ours = FlutterError.onError!;
    final oursUncaught = PlatformDispatcher.instance.onError!;
    void later(FlutterErrorDetails details) => ours(details);
    bool laterUncaught(Object error, StackTrace stack) =>
        oursUncaught(error, stack);
    FlutterError.onError = later;
    PlatformDispatcher.instance.onError = laterUncaught;

    source.dispose();
    FlutterError.reportError(FlutterErrorDetails(exception: StateError('bug')));
    _raiseUncaught(StateError('a bug'));

    expect(FlutterError.onError, later);
    expect(PlatformDispatcher.instance.onError, laterUncaught);
    expect(earlier, hasLength(1));
    expect(reports, isEmpty);
  });

  test('#543 AC-6: a listener that throws lets nothing escape, and the next '
      'error is still reported', () {
    listen().onReport = (report) {
      reports.add(report);
      throw StateError('a failing listener');
    };

    for (var i = 0; i < 2; i++) {
      FlutterError.reportError(FlutterErrorDetails(exception: TypeError()));
    }

    expect(earlier, hasLength(2));
    expect(reports, hasLength(2));
  });

  test('#543 AC-6: an error raised while handling one is not reported, but '
      'the earlier handler gets it', () {
    listen().onReport = (report) {
      reports.add(report);
      FlutterError.reportError(
        FlutterErrorDetails(exception: StateError('raised while handling')),
      );
    };

    FlutterError.reportError(FlutterErrorDetails(exception: TypeError()));

    expect(earlier, hasLength(2));
    expect(reports, hasLength(1));
  });
}
