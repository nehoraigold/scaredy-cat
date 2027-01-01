import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_progress.dart';
import 'package:scaredy_cat/application/walkthrough/warning_trial.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen.dart';

/// The walkthrough, pushed over the app shell from Settings. It never
/// touches playback.
///
/// Each visit gets its own progress and warning trial, disposed with the
/// route, so a visit always starts at the first step, untried.
class WalkthroughRoute extends ScreenSlideRoute<void> {
  WalkthroughRoute._()
    : super(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => WalkthroughProgress()),
            ChangeNotifierProvider(
              create: (context) => WarningTrial(context.read<HapticDevice>()),
            ),
          ],
          child: const WalkthroughScreen(),
        ),
      );

  /// Forgets any earlier save failure, which the Spoiler-free step would
  /// otherwise show, and pushes the walkthrough, unless this context's route
  /// is no longer on top. It's cleared before the push, never while the new
  /// screen builds.
  static void open(BuildContext context) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<SettingsSaveStatus>().clear();
    Navigator.of(context).push(WalkthroughRoute._());
  }
}
