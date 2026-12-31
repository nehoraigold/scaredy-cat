import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

/// Background warnings where the platform has none (web and desktop):
/// always unsupported, nothing is ever pending, and a test can't be sent.
class NoBackgroundWarnings
    implements
        BackgroundWarningPermission,
        BackgroundWarningScheduler,
        WarningTestSender {
  const NoBackgroundWarnings();

  @override
  Future<BackgroundWarningAccess> check() async =>
      BackgroundWarningAccess.unsupported;

  @override
  Future<BackgroundWarningAccess> request() async =>
      BackgroundWarningAccess.unsupported;

  @override
  Future<Set<DateTime>> scheduleAt(List<DateTime> times) async => const {};

  @override
  void cancelAll() {}

  @override
  Future<int?> takeBackAll() async => 0;

  @override
  Future<void> sendAt(DateTime time) async => throw const WarningTestNotSent();

  @override
  Future<void> cancel() async {}
}
