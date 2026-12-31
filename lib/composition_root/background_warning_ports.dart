import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_sender.dart';

/// How this platform warns while the app is not in use.
final class BackgroundWarningPorts {
  const BackgroundWarningPorts({
    required this.permission,
    required this.scheduler,
    required this.testSender,
    required this.destination,
  });

  final BackgroundWarningPermission permission;
  final BackgroundWarningScheduler scheduler;
  final WarningTestSender testSender;
  final WarningDestination destination;
}
