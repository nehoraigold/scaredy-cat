import 'package:scaredy_cat/domain/warnings/warning_destination.dart';

/// The app's one decision about where background warnings arrive. iOS sends
/// them to a worn Apple Watch while the phone is locked. A later
/// phone-or-watch setting changes only this.
abstract final class WarningRouting {
  static WarningDestination destination({
    required bool hasNotifications,
    required bool canPairWatch,
  }) {
    if (!hasNotifications) return WarningDestination.none;
    return canPairWatch
        ? WarningDestination.phoneOrWatch
        : WarningDestination.phone;
  }
}
