import 'package:flutter/widgets.dart';

/// One yes/no answer from Flutter's app lifecycle, telling its listener only
/// when the answer changes.
class LifecycleFlag {
  LifecycleFlag(this._answerFor, {WidgetsBinding? binding})
    : _value = _answerFor((binding ?? WidgetsBinding.instance).lifecycleState) {
    _listener = AppLifecycleListener(binding: binding, onStateChange: _update);
  }

  /// The answer in a state. Null means the platform hasn't reported one yet,
  /// as at launch.
  final bool Function(AppLifecycleState? state) _answerFor;
  late final AppLifecycleListener _listener;
  bool _value;
  void Function() _onChanged = _ignore;

  bool get value => _value;

  set onChanged(void Function() listener) => _onChanged = listener;

  void dispose() {
    _onChanged = _ignore;
    _listener.dispose();
  }

  void _update(AppLifecycleState state) {
    final value = _answerFor(state);
    if (value == _value) return;
    _value = value;
    _onChanged();
  }

  static void _ignore() {}
}
