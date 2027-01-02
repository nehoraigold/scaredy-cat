import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/timer_action.dart';

/// One thing the viewer did, with nothing about the viewer or the movie.
final class UsageEvent {
  UsageEvent.timer(TimerAction action)
    : kind = DiagnosticKind.timer,
      name = action.name;

  /// Says which setting changed, never to what.
  const UsageEvent.settingChanged(this.name) : kind = DiagnosticKind.setting;

  final DiagnosticKind kind;
  final String name;
}
