import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';

/// The crashes that closed earlier runs of the app, as the system reports
/// them.
abstract interface class NativeCrashSource {
  /// Starts handing over each crash once, soon or much later, until
  /// [dispose]. A failure to get them is never reported.
  set onCrash(void Function(NativeCrash crash) listener);

  void dispose();
}
