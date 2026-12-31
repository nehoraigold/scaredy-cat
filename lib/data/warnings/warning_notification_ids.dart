import 'package:scaredy_cat/domain/warnings/background_warning_plan.dart';

/// The only place notification ids are chosen. Movie warnings and the
/// warning test never share an id, so neither cancels the other.
abstract final class WarningNotificationIds {
  static final List<int> movieIds = List.unmodifiable(
    List.generate(BackgroundWarningPlan.maxPending, (id) => id),
  );

  static const int testId = BackgroundWarningPlan.maxPending;
}
