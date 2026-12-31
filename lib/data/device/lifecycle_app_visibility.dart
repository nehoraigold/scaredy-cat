import 'package:flutter/widgets.dart';

import 'package:scaredy_cat/data/device/lifecycle_flag.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';

/// Whether the app is on screen, from Flutter's app lifecycle.
///
/// Control Center and system prompts make the app inactive but leave it
/// visible, so only hidden and later states count as off screen.
class LifecycleAppVisibility implements AppVisibility {
  LifecycleAppVisibility({WidgetsBinding? binding})
    : _shown = LifecycleFlag(isShown, binding: binding);

  final LifecycleFlag _shown;

  @override
  bool get isVisible => _shown.value;

  @override
  set onChanged(void Function() listener) => _shown.onChanged = listener;

  @override
  void dispose() => _shown.dispose();

  /// Null means the platform hasn't reported a state yet, as at launch.
  static bool isShown(AppLifecycleState? state) => switch (state) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
  };
}
