import 'dart:async';

import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';

/// A permission whose answers the test sets. With [isPending], calls wait
/// until [answer] completes them.
class FakeBackgroundWarningPermission implements BackgroundWarningPermission {
  FakeBackgroundWarningPermission({
    this.access = BackgroundWarningAccess.unsupported,
    this.accessAfterRequest = BackgroundWarningAccess.allowed,
  });

  /// What [check] reports.
  BackgroundWarningAccess access;

  /// What [request] reports, and what [check] reports after it.
  BackgroundWarningAccess accessAfterRequest;

  bool isPending = false;
  int checks = 0;
  int requests = 0;
  final _waiting = <Completer<void>>[];

  @override
  Future<BackgroundWarningAccess> check() async {
    checks++;
    await _wait();
    return access;
  }

  @override
  Future<BackgroundWarningAccess> request() async {
    requests++;
    await _wait();
    access = accessAfterRequest;
    return access;
  }

  /// Lets every waiting call finish.
  void answer() {
    for (final call in _waiting) {
      call.complete();
    }
    _waiting.clear();
  }

  Future<void> _wait() {
    if (!isPending) return Future.value();
    final call = Completer<void>();
    _waiting.add(call);
    return call.future;
  }
}
