import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

/// The About page, pushed over the app shell from Settings. Back returns to
/// the Settings tab.
class AboutRoute extends ScreenSlideRoute<void> {
  AboutRoute._() : super(builder: (_) => const AboutScreen());

  /// Pushes About, unless this context's route is no longer on top.
  static void open(BuildContext context) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).push(AboutRoute._());
  }
}
