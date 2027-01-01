import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/data/diagnostics/report_text.dart';

/// A stack trace as the code locations in it. A line that isn't one is left
/// out, never sent raw: on the web a stack starts with the error's message.
abstract final class ReportedStack {
  static const maxFrames = 20;

  /// The schemes whose paths name only code. Any other path, such as
  /// `file:///Users/jane/...`, can name a person.
  static const _codeSchemes = {'package', 'dart'};
  static final _pathSeparator = RegExp(r'[/\\]');

  /// What [StackFrame] says when a line names no file.
  static const _unknownPath = '<unknown>';

  static List<String> framesOf(StackTrace? stack) {
    if (stack == null) return const [];
    final lines = FlutterError.demangleStackTrace(stack).toString().split('\n');
    return List.unmodifiable(
      lines.map(_parse).nonNulls.map(_describe).take(maxFrames),
    );
  }

  // For a line it can't read, the parser returns null, asserts in a debug
  // build or throws a TypeError in a release one.
  static StackFrame? _parse(String line) {
    final text = line.trim();
    if (text.isEmpty) return null;
    try {
      final frame = StackFrame.fromStackTraceLine(text);
      return frame != null && _hasFile(frame) ? frame : null;
    } on Object {
      return null;
    }
  }

  // Besides markers such as an async gap, this leaves out a release web
  // build's frames: they say nothing useful, and the parser takes any line
  // that starts with "at", even one from the error's message, for one.
  static bool _hasFile(StackFrame frame) =>
      frame.packagePath.isNotEmpty && frame.packagePath != _unknownPath;

  static String _describe(StackFrame frame) {
    // A function has no class, and an unnamed constructor no method.
    final call = [
      frame.className,
      frame.method,
    ].where((name) => name.isNotEmpty).join('.');
    final location = [
      _fileOf(frame),
      if (frame.line >= 0) frame.line,
      if (frame.column >= 0) frame.column,
    ].join(':');
    return ReportText.limit('$call ($location)');
  }

  static String _fileOf(StackFrame frame) =>
      _codeSchemes.contains(frame.packageScheme)
      ? '${frame.packageScheme}:${frame.package}/${frame.packagePath}'
      : frame.packagePath.split(_pathSeparator).last;
}
