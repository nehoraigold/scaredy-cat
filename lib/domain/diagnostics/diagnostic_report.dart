import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';

/// One thing that went wrong, with nothing about the viewer or the movie.
final class DiagnosticReport {
  const DiagnosticReport({
    required this.kind,
    required this.name,
    required this.platform,
    required this.build,
    this.library,
    this.action,
    this.frames = const [],
  });

  final DiagnosticKind kind;

  /// The error's type, such as `PlatformException`. Never its message.
  final String name;

  /// Such as `ios` or `web`.
  final String platform;
  final BuildInfo build;

  /// The part of the code that reported it, as that code names itself.
  final String? library;

  /// What the app was doing, from text written in code.
  final String? action;

  /// Where it happened, innermost call first.
  final List<String> frames;

  /// The same for two reports of the same failure.
  String get signature =>
      [kind.name, name, library ?? '', action ?? '', ...frames].join('\n');
}
