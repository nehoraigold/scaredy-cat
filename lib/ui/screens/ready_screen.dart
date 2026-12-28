import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/navigation/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/screen_slide_route.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/ready_checks.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/ready_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Confirms the movie, lets the user test vibration, and starts the timer
/// when the movie itself begins. Shows no scares, so it can't spoil any.
class ReadyScreen extends StatelessWidget {
  const ReadyScreen(this.movie, {super.key});

  final Movie movie;

  static const instruction = ReadyLayout.instruction;
  static const testLabel = ReadyChecks.testLabel;
  static const startLabel = 'Start';

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: ScreenBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [ReadyLayout(movie.title), const BottomFade()],
      ),
    ),
    bottomNavigationBar: FloatingBottomBar(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.dockEdge),
        child: PrimaryActionButton(
          label: startLabel,
          glyph: AppGlyph.play,
          onPressed: () => _start(context),
        ),
      ),
    ),
  );

  // Once Start or Back has popped this route, a second tap in the same frame
  // would otherwise pop the Movie screen too. Start pops in place because the
  // Movie screen below has already switched to the timer, so leaving reads
  // as a cross-fade to it.
  void _start(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<PlaybackController>().start();
    ScreenSlideRoute.popInPlace(context);
  }
}
