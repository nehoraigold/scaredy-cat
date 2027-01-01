import 'package:scaredy_cat/data/diagnostics/ios_call_stack.dart';
import 'package:scaredy_cat/data/diagnostics/report_text.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';

/// Picks what a report says about a crash from the values the native code
/// sends. It gives null when they aren't a crash or can't be read.
final class NativeCrashReportBuilder {
  const NativeCrashReportBuilder({required this.platform, required this.build});

  final String platform;

  /// This build, which isn't always the one that crashed.
  final BuildInfo build;

  static const _time = 'time';
  static const _signal = 'signal';
  static const _isCurrentBuild = 'isCurrentBuild';
  static const _version = 'version';
  static const _build = 'build';
  static const _callStack = 'callStack';

  /// SIGKILL, which iOS uses when the system or the viewer closes the app.
  static const _killSignal = 9;

  NativeCrash? fromAndroid(Object? values) => switch (values) {
    {_time: final int time, _isCurrentBuild: final bool isCurrentBuild}
        when (values[_signal] is int?) =>
      _crash(
        time,
        // Android gives a signal for native crashes only.
        name: _signalName(values) ?? 'uncaught exception',
        build: isCurrentBuild ? build : BuildInfo.unknown,
      ),
    _ => null,
  };

  NativeCrash? fromIos(Object? values) => switch (values) {
    {_time: final int time} when values[_signal] != _killSignal => _crash(
      time,
      name: _signalName(values) ?? 'unknown',
      build: _crashedIosBuild(values),
      frames: IosCallStack.framesOf(values[_callStack]),
    ),
    _ => null,
  };

  static String? _signalName(Map<Object?, Object?> values) =>
      switch (values[_signal]) {
        final int signal => 'signal $signal',
        _ => null,
      };

  static BuildInfo _crashedIosBuild(Map<Object?, Object?> values) => BuildInfo(
    versionName: switch (values[_version]) {
      final String version => ReportText.limit(version),
      _ => null,
    },
    buildNumber: switch (values[_build]) {
      final String number => int.tryParse(number),
      _ => null,
    },
  );

  NativeCrash _crash(
    int time, {
    required String name,
    required BuildInfo build,
    List<String> frames = const [],
  }) => NativeCrash(
    notBefore: DateTime.fromMillisecondsSinceEpoch(time, isUtc: true),
    report: DiagnosticReport(
      kind: DiagnosticKind.crash,
      name: name,
      platform: platform,
      build: build,
      frames: frames,
    ),
  );
}
