import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports_factory.dart';
import 'package:scaredy_cat/data/diagnostics/android_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/ios_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/no_native_crashes.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

import '../fakes/fake_crash_channel.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_capture.dart';
import 'startup_harness.dart';

const _stamp = BuildInfo(
  versionName: '1.2.3',
  buildNumber: 7,
  commit: 'abc1234',
);

DiagnosticsPorts? _portsOf(StartupHarness app) =>
    DiagnosticsPortsFactory.create(
      app.inputs,
      preferenceStore: InMemoryPreferenceStore(),
      buildInfo: _stamp,
    );

void main() {
  for (final (platform, isWeb, name) in [
    (TargetPlatform.android, false, 'android'),
    (TargetPlatform.iOS, false, 'ios'),
    (TargetPlatform.macOS, false, 'macos'),
    (TargetPlatform.iOS, true, 'web'),
  ]) {
    test('#543 AC-16: a $name build sends its platform and build '
        'stamp', () async {
      captureReports();
      late final http.Request request;
      final ports = _portsOf(
        StartupHarness(
          platform: platform,
          isWeb: isWeb,
          backendUrl: 'https://example.test/',
          backend: (sent) async {
            request = sent;
            return http.Response('', 202);
          },
        ),
      )!;
      late final DiagnosticReport report;
      final source = ports.createErrorSource()
        ..onReport = (raised) => report = raised;
      addTearDown(source.dispose);

      FlutterError.reportError(FlutterErrorDetails(exception: StateError('')));
      await ports.sender.send([report]);

      final body = jsonDecode(request.body) as Map<String, Object?>;
      final sent = (body['reports']! as List<Object?>).single;
      expect(sent, containsPair('platform', name));
      expect(sent, containsPair('version', '1.2.3'));
      expect(sent, containsPair('build', 7));
      expect(sent, containsPair('commit', 'abc1234'));
    });
  }

  for (final (platform, isWeb, type, calls) in [
    (TargetPlatform.android, false, isA<AndroidCrashSource>(), ['start']),
    (TargetPlatform.iOS, false, isA<IosCrashSource>(), ['start']),
    (TargetPlatform.android, true, isA<NoNativeCrashes>(), <String>[]),
    (TargetPlatform.iOS, true, isA<NoNativeCrashes>(), <String>[]),
    (TargetPlatform.macOS, false, isA<NoNativeCrashes>(), <String>[]),
    (TargetPlatform.windows, false, isA<NoNativeCrashes>(), <String>[]),
  ]) {
    test(
      '#544 AC-48: a build for ${platform.name}${isWeb ? ' on the web' : ''} '
      'gets its own crash source, which calls $calls',
      () async {
        final channel = FakeCrashChannel.start();
        final ports = _portsOf(
          StartupHarness(
            platform: platform,
            isWeb: isWeb,
            backendUrl: 'https://example.test/',
          ),
        )!;

        final source = ports.createCrashSource()..onCrash = (_) {};
        addTearDown(source.dispose);
        await pumpEventQueue();

        expect(source, type);
        expect(channel.calls, calls);
      },
    );
  }

  test('#543 AC-42: a build with no backend has no diagnostics', () {
    expect(_portsOf(StartupHarness()), isNull);
  });
}
