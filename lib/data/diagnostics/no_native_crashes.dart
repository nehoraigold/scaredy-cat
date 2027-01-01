import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';

/// For the web and desktop, where the system gives no crash details.
class NoNativeCrashes implements NativeCrashSource {
  const NoNativeCrashes();

  @override
  set onCrash(void Function(NativeCrash crash) listener) {}

  @override
  void dispose() {}
}
