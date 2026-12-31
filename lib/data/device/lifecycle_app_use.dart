import 'package:flutter/widgets.dart';

import 'package:scaredy_cat/data/device/lifecycle_flag.dart';
import 'package:scaredy_cat/domain/device/app_use.dart';

/// Whether the viewer is using the app, from Flutter's app lifecycle.
///
/// The app can be closed straight from the app switcher, which only makes it
/// inactive, so every reported state but resumed ends its use.
class LifecycleAppUse implements AppUse {
  LifecycleAppUse({WidgetsBinding? binding})
    : _used = LifecycleFlag(_isUsed, binding: binding);

  final LifecycleFlag _used;

  @override
  bool get isInUse => _used.value;

  @override
  set onChanged(void Function() listener) => _used.onChanged = listener;

  @override
  void dispose() => _used.dispose();

  static bool _isUsed(AppLifecycleState? state) =>
      state == null || state == AppLifecycleState.resumed;
}
