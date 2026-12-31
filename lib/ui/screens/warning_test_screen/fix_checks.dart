import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/fix_check.dart';

/// What to check when the test warning wasn't felt, in order: the only home
/// of this text. The iPhone text is the owner-approved text of #262. The app
/// can't tell whether a watch is paired, so Apple Watch comes last.
abstract final class FixChecks {
  static List<FixCheck> of(WarningDestination destination) =>
      switch (destination) {
        WarningDestination.phoneOrWatch => iPhone,
        WarningDestination.phone => android,
        WarningDestination.none => const [],
      };

  static const iPhone = [
    FixCheck('Focus is on', [
      'Swipe down from the top right and look at Focus. If one is on, turn '
          'it off.',
      'Or open Settings › Focus, pick it, and under Apps allow $appName.',
    ]),
    FixCheck('Vibration is off', [
      'Settings › Accessibility › Touch: turn on Vibration.',
    ]),
    FixCheck('Notifications are off for $appName', [
      'Settings › Notifications › $appName: turn on Allow Notifications.',
    ]),
    FixCheck('Apple Watch', [
      'Warnings can show on your watch. To feel them there, open Settings › '
          'Sounds & Haptics on the watch and turn on Haptic Alerts.',
    ]),
  ];

  static const android = [
    FixCheck('Notifications for $appName', [
      "Check $appName's notification settings: vibration must be on.",
    ]),
  ];
}
