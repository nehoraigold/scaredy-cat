import 'dart:convert';

import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';

/// The one home of the reports' JSON format, for both the request and the
/// queue saved on the device. The build time is left out, because no report
/// says when anything happened.
final class DiagnosticReportCodec {
  const DiagnosticReportCodec();

  static const _reports = 'reports';
  static const _kind = 'kind';
  static const _name = 'name';
  static const _library = 'library';
  static const _action = 'action';
  static const _frames = 'frames';
  static const _platform = 'platform';
  static const _version = 'version';
  static const _build = 'build';
  static const _commit = 'commit';

  String encode(List<DiagnosticReport> reports) => jsonEncode({
    _reports: [for (final report in reports) _encodeReport(report)],
  });

  static Map<String, Object> _encodeReport(DiagnosticReport report) => {
    _kind: report.kind.name,
    _name: report.name,
    _library: ?report.library,
    _action: ?report.action,
    _frames: report.frames,
    _platform: report.platform,
    _version: ?report.build.versionName,
    _build: ?report.build.buildNumber,
    _commit: ?report.build.commit,
  };

  /// Leaves out whatever [encode] can't have written, and never throws: a
  /// report lost is better than a report about reports.
  List<DiagnosticReport> decode(String text) {
    try {
      return switch (jsonDecode(text)) {
        {_reports: final List<Object?> reports} => [
          for (final report in reports) ?_decodeReport(report),
        ],
        _ => const [],
      };
    } on FormatException {
      return const [];
    }
  }

  static DiagnosticReport? _decodeReport(Object? json) => switch (json) {
    {
      _kind: final String kindName,
      _name: final String name,
      _frames: final List<Object?> frames,
      _platform: final String platform,
    } =>
      switch (DiagnosticKind.values.asNameMap()[kindName]) {
        null => null,
        final kind => DiagnosticReport(
          kind: kind,
          name: name,
          library: _optional(json, _library),
          action: _optional(json, _action),
          frames: frames.whereType<String>().toList(),
          platform: platform,
          build: BuildInfo(
            versionName: _optional(json, _version),
            buildNumber: _optional(json, _build),
            commit: _optional(json, _commit),
          ),
        ),
      },
    _ => null,
  };

  static T? _optional<T extends Object>(
    Map<Object?, Object?> json,
    String key,
  ) => switch (json[key]) {
    final T value => value,
    _ => null,
  };
}
