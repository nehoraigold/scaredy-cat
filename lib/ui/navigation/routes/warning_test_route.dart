import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/create_warning_test.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/navigation/routes/start_background_warning_check.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen.dart';

/// The background warning test, pushed over Settings › Warnings or a Movie
/// page.
///
/// Each visit gets its own test run and permission check, disposed with the
/// route, so a visit always starts at the beginning and leaving cancels a
/// test still waiting. It leaves the save status alone, so a failed save of
/// the answer shows on Warnings when the viewer returns.
class WarningTestRoute extends ScreenSlideRoute<void> {
  WarningTestRoute._()
    : super(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) => context.read<CreateWarningTest>()(),
            ),
            ChangeNotifierProvider(create: startBackgroundWarningCheck),
          ],
          child: const WarningTestScreen(),
        ),
      );

  /// Pushes the test, unless this context's route is no longer on top.
  static void open(BuildContext context) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).push(WarningTestRoute._());
  }
}
