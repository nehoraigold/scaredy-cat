import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/background_warning_check.dart';
import 'package:scaredy_cat/application/haptic_check_controller.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/haptic_device.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/navigation/screen_slide_route.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

/// The page between a movie and its timer, pushed over the Movie screen.
///
/// Each visit gets its own [HapticCheckController] and
/// [BackgroundWarningCheck], disposed with the route, so a check never
/// carries over from an earlier visit, and a permission changed in the phone
/// settings shows on the next visit.
class ReadyRoute extends ScreenSlideRoute<void> {
  ReadyRoute._(Movie movie)
    : super(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) =>
                  HapticCheckController(context.read<HapticDevice>()),
            ),
            ChangeNotifierProvider(create: _startBackgroundWarningCheck),
          ],
          child: ReadyScreen(movie),
        ),
      );

  /// Selects [movie] for playback and pushes its Ready screen, unless this
  /// context's route is no longer on top. Selecting a different movie ends
  /// the current session, so callers ask first while another movie plays.
  static void open(BuildContext context, Movie movie) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<MovieSelection>().select(movie);
    Navigator.of(context).push(ReadyRoute._(movie));
  }

  static BackgroundWarningCheck _startBackgroundWarningCheck(
    BuildContext context,
  ) {
    final check = BackgroundWarningCheck(
      context.read<BackgroundWarningPermission>(),
    );
    unawaited(check.check());
    return check;
  }
}
