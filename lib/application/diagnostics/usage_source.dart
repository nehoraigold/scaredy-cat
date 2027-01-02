import 'package:scaredy_cat/domain/diagnostics/usage_event.dart';

/// Tells what the viewer does in one part of the app, whether or not it may
/// be recorded.
abstract interface class UsageSource {
  /// Called with each event, until [dispose].
  set onEvent(void Function(UsageEvent event) listener);

  void dispose();
}
