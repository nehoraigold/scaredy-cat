import 'dart:async';

import 'package:scaredy_cat/domain/warnings/warning_test_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

/// Records every call, in order: a send as its due time, a cancel as null.
/// [pending] is the test a real sender would hold. Set [failSends] to make
/// sends throw, or [holdSends] to keep them in flight until [releaseSends].
class RecordingWarningTestSender implements WarningTestSender {
  final calls = <DateTime?>[];
  bool failSends = false;
  bool holdSends = false;
  DateTime? pending;
  final _held = <Completer<void>>[];

  Iterable<DateTime> get sends => calls.whereType<DateTime>();

  int get cancels => calls.where((call) => call == null).length;

  @override
  Future<void> sendAt(DateTime time) async {
    calls.add(time);
    if (holdSends) {
      final held = Completer<void>();
      _held.add(held);
      await held.future;
    }
    if (failSends) throw const WarningTestNotSent();
    pending = time;
  }

  @override
  Future<void> cancel() async {
    calls.add(null);
    pending = null;
  }

  void releaseSends() {
    for (final held in _held) {
      held.complete();
    }
    _held.clear();
  }
}
