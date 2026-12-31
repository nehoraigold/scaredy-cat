import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';

/// The page that shows one Settings area, pushed over the app shell. Back
/// returns to the Settings tab.
class SettingsAreaRoute extends ScreenSlideRoute<void> {
  SettingsAreaRoute._(SettingsArea area)
    : super(builder: (_) => SettingsAreaScreen(area));

  /// Forgets any earlier save failure and pushes [area]'s screen, unless this
  /// context's route is no longer on top. The save status covers every
  /// area, so without the clear another area's failure would show here.
  /// It's cleared before the push, never while the new screen builds.
  static void open(BuildContext context, SettingsArea area) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<SettingsSaveStatus>().clear();
    Navigator.of(context).push(SettingsAreaRoute._(area));
  }
}
