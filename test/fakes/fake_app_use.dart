import 'package:scaredy_cat/domain/device/app_use.dart';

/// App use the test ends and resumes, telling the listener like the real one.
class FakeAppUse implements AppUse {
  void Function()? _listener;
  bool _isInUse = true;
  bool isDisposed = false;

  @override
  bool get isInUse => _isInUse;

  @override
  set onChanged(void Function() listener) => _listener = listener;

  /// The viewer leaves, or only opens the app switcher.
  void leave() => _set(isInUse: false);

  void comeBack() => _set(isInUse: true);

  @override
  void dispose() {
    isDisposed = true;
    _listener = null;
  }

  void _set({required bool isInUse}) {
    _isInUse = isInUse;
    _listener?.call();
  }
}
