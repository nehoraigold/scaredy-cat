import 'dart:async';
import 'dart:math';

import 'package:scaredy_cat/data/diagnostics/crash_channel.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

/// Android's record of how the app's earlier runs ended. Android returns the
/// same crashes at every launch, so this remembers the newest one it saw.
class AndroidCrashSource implements NativeCrashSource {
  AndroidCrashSource(this._builder, this._preferences);

  /// In milliseconds since the epoch.
  static const lastSeenKey = 'last_crash_seen';

  final NativeCrashReportBuilder _builder;
  final PreferenceStore _preferences;
  void Function(NativeCrash crash)? _listener;

  @override
  set onCrash(void Function(NativeCrash crash) listener) {
    _listener = listener;
    unawaited(_handOver());
  }

  Future<void> _handOver() async {
    for (final crash in await _takeUnseen()) {
      _listener?.call(crash);
    }
  }

  // Saves before anything is handed over, so a crash can be lost but never
  // sent twice. When the channel or the storage fails nothing is handed over,
  // and the next launch tries again.
  Future<List<NativeCrash>> _takeUnseen() async {
    try {
      final exits = await CrashChannel.channel.invokeMethod<Object>(
        CrashChannel.start,
      );
      final lastSeen = await _preferences.readInt(lastSeenKey);
      final crashes = _crashesIn(exits, after: lastSeen);
      if (crashes.isEmpty) return const [];
      final newest = crashes.map(_timeOf).reduce(max);
      await _preferences.writeInt(lastSeenKey, value: newest);
      return crashes;
    } on Exception {
      return const [];
    }
  }

  List<NativeCrash> _crashesIn(Object? exits, {required int? after}) => [
    if (exits is List<Object?>)
      for (final exit in exits)
        if (_builder.fromAndroid(exit) case final crash?
            when after == null || _timeOf(crash) > after)
          crash,
  ];

  static int _timeOf(NativeCrash crash) =>
      crash.notBefore.millisecondsSinceEpoch;

  @override
  void dispose() => _listener = null;
}
