import 'package:scaredy_cat/application/diagnostics/report_queue.dart';

/// The usage events not sent yet. It keeps repeats, because two of the same
/// are two events. It's a type of its own because `provider` finds objects by
/// type.
class UsageQueue extends ReportQueue {
  UsageQueue(super.store) : super(limit: maxEvents, keepsRepeats: true);

  static const maxEvents = 100;
}
