import 'dart:convert';

import 'package:scaredy_cat/data/diagnostics/report_text.dart';
import 'package:scaredy_cat/data/diagnostics/reported_stack.dart';

/// The crashed thread's code locations in MetricKit's call stack JSON.
/// Anything unexpected gives fewer frames or none, never raw text.
abstract final class IosCallStack {
  /// The binaries built with the app, which are the same on every phone. A
  /// system binary's UUID would give away the iOS version, so only its name
  /// is kept.
  static const _ownBinaries = {'Runner', 'App', 'Flutter'};

  static List<String> framesOf(Object? json) {
    final thread = json is String ? _crashedThread(_decode(json)) : null;
    if (thread == null) return const [];
    return List.unmodifiable(
      _framesOf(thread).map(_describe).nonNulls.take(ReportedStack.maxFrames),
    );
  }

  static Object? _decode(String json) {
    try {
      return jsonDecode(json);
    } on FormatException {
      return null;
    }
  }

  static Map<Object?, Object?>? _crashedThread(Object? tree) => switch (tree) {
    {'callStacks': final List<Object?> threads} =>
      threads
          .whereType<Map<Object?, Object?>>()
          .where((thread) => thread['threadAttributed'] == true)
          .firstOrNull,
    _ => null,
  };

  // Each frame holds the next one. Only a stack sampled many times branches,
  // and a crash is one sample.
  static Iterable<Map<Object?, Object?>> _framesOf(
    Map<Object?, Object?> thread,
  ) sync* {
    var frame = _firstIn(thread['callStackRootFrames']);
    while (frame != null) {
      yield frame;
      frame = _firstIn(frame['subFrames']);
    }
  }

  static Map<Object?, Object?>? _firstIn(Object? frames) => switch (frames) {
    [final Map<Object?, Object?> first, ...] => first,
    _ => null,
  };

  static String? _describe(Map<Object?, Object?> frame) => switch (frame) {
    {
      'binaryName': final String name,
      'binaryUUID': final String uuid,
      'offsetIntoBinaryTextSegment': final int offset,
    }
        when _ownBinaries.contains(name) =>
      ReportText.limit('$name ($uuid:$offset)'),
    {'binaryName': final String name} => ReportText.limit(name),
    _ => null,
  };
}
