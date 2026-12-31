import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/content_below_builder.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_dial_geometry.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The timer ring, with the next scare's type inside it and its description
/// under it. The ring's size and place depend only on the space and the text
/// size, never on the scare or on what [visibility] shows, so it doesn't move
/// mid-movie or give away a hidden description. A description that doesn't
/// fit scrolls together with the ring, under a fade that shows there's more.
///
/// A part that [visibility] hides is never built, so screen readers can't
/// reach it either.
class MovieTimerDial extends StatelessWidget {
  const MovieTimerDial(this.playback, {required this.visibility, super.key});

  final PlaybackController playback;
  final TimerVisibility visibility;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final geometry = TimerDialGeometry.fit(
        constraints.biggest,
        detailsHeight: NextScareDetails.heightKept(
          MediaQuery.textScalerOf(context),
        ),
      );
      return ContentBelowBuilder(
        overlay: _fade,
        child: SingleChildScrollView(child: _ringOverDescription(geometry)),
      );
    },
  );

  static Widget _fade(double contentBelow) => contentBelow > 0
      ? const BottomFade(height: AppTimerLayout.detailsFade)
      : const SizedBox.shrink();

  Widget _ringOverDescription(TimerDialGeometry geometry) => Column(
    children: [
      SizedBox(height: geometry.above),
      SizedBox.square(
        dimension: geometry.ring,
        child: MovieTimerRing(playback, visibility: visibility),
      ),
      ConstrainedBox(
        constraints: BoxConstraints(minHeight: geometry.below),
        child: Center(child: _description()),
      ),
    ],
  );

  Widget? _description() {
    final description = playback.nextJumpScare?.description ?? '';
    if (!visibility.showsDescription || description.trim().isEmpty) return null;
    return NextScareDetails(description);
  }
}
