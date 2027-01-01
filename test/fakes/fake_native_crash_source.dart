import 'package:scaredy_cat/domain/diagnostics/native_crash.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';

/// A [NativeCrashSource] whose crashes the test hands over.
class FakeNativeCrashSource implements NativeCrashSource {
  void Function(NativeCrash crash)? _listener;
  bool isDisposed = false;

  bool get isListenedTo => _listener != null;

  @override
  set onCrash(void Function(NativeCrash crash) listener) =>
      _listener = listener;

  void handOver(NativeCrash crash) => _listener?.call(crash);

  @override
  void dispose() {
    isDisposed = true;
    _listener = null;
  }
}
