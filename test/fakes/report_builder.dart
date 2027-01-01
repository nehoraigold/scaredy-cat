import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';

/// A report of a failure named [name]. Two with the same values are the same
/// failure, but not the same report.
DiagnosticReport buildReport({
  String name = 'StateError',
  DiagnosticKind kind = DiagnosticKind.error,
  String? library,
  String? action,
  List<String> frames = const [],
  BuildInfo build = BuildInfo.unknown,
}) => DiagnosticReport(
  kind: kind,
  name: name,
  library: library,
  action: action,
  frames: frames,
  platform: 'android',
  build: build,
);

/// A crash named [name] that happened at [notBefore] or later.
NativeCrash buildCrash({
  required DateTime notBefore,
  String name = 'signal 11',
  List<String> frames = const [],
  BuildInfo build = BuildInfo.unknown,
}) => NativeCrash(
  notBefore: notBefore,
  report: buildReport(
    kind: DiagnosticKind.crash,
    name: name,
    frames: frames,
    build: build,
  ),
);

/// [count] reports of different failures: Error0, Error1 and so on.
List<DiagnosticReport> differentReports(int count) => [
  for (var i = 0; i < count; i++) buildReport(name: 'Error$i'),
];

List<String> namesOf(Iterable<DiagnosticReport> reports) => [
  for (final report in reports) report.name,
];
