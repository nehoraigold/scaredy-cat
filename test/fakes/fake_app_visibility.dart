import 'package:scaredy_cat/domain/device/app_visibility.dart';

/// Visibility the test sets, telling the listener like the real one.
class FakeAppVisibility implements AppVisibility {
  void Function()? _listener;
  bool _isVisible = true;
  bool isDisposed = false;

  @override
  bool get isVisible => _isVisible;

  @override
  set onChanged(void Function() listener) => _listener = listener;

  void hide() => _set(isVisible: false);

  void show() => _set(isVisible: true);

  @override
  void dispose() {
    isDisposed = true;
    _listener = null;
  }

  void _set({required bool isVisible}) {
    _isVisible = isVisible;
    _listener?.call();
  }
}
