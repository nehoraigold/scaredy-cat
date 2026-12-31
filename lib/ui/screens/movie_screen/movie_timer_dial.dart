import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/application/playback/timer_reading.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/content_below_builder.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer_dot_drag.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_dial_geometry.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The timer ring, with the next scare's type inside it and its description
/// under it. The ring's size and place depend only on the space and the text
/// size, never on the scare or on what [visibility] shows, so it doesn't move
/// mid-movie or give away a hidden description. A description that doesn't
/// fit scrolls together with the ring, under a fade that shows there's more.
///
/// While the viewer drags the dot, all of it shows the dragged time. A part
/// that [visibility] hides is never built, so screen readers can't reach it.
class MovieTimerDial extends StatefulWidget {
  const MovieTimerDial(
    this.playback, {
    required this.visibility,
    required this.isCompact,
    super.key,
  });

  final PlaybackController playback;
  final TimerVisibility visibility;

  /// Whether the screen is short, so the ring may sit closer to the header.
  final bool isCompact;

  /// Beside everything on the timer but the dial itself, whose dot has a halo
  /// and a grab circle that reach into the sides.
  static const sides = EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge);

  @override
  State<MovieTimerDial> createState() => _MovieTimerDialState();
}

class _MovieTimerDialState extends State<MovieTimerDial> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drags = context.watch<PlaybackDragController>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final geometry = TimerDialGeometry.fit(
          MovieTimerDial.sides.deflateSize(constraints.biggest),
          detailsHeight: NextScareDetails.heightKept(
            MediaQuery.textScalerOf(context),
          ),
          leastAbove: widget.isCompact ? AppSpacing.sm : AppSpacing.md,
        );
        return ContentBelowBuilder(
          overlay: _fade,
          child: SingleChildScrollView(
            controller: _scroll,
            child: _dial(drags, geometry, constraints.maxWidth),
          ),
        );
      },
    );
  }

  static Widget _fade(double contentBelow) => contentBelow > 0
      ? const BottomFade(height: AppTimerLayout.detailsFade)
      : const SizedBox.shrink();

  Widget _dial(
    PlaybackDragController drags,
    TimerDialGeometry geometry,
    double width,
  ) {
    final MovieTimerDial(:playback, :visibility) = widget;
    final drag = drags.drag;
    final reading = drag == null
        ? playback.reading
        : playback.readingWhile(drag);
    return TimerDotDrag(
      ring: geometry.ringIn(width),
      progress: playback.canMoveOnRing(visibility) ? reading.progress : null,
      onGrab: drags.grab,
      onTurn: drags.turnBy,
      onRelease: drags.release,
      onCancel: drags.cancel,
      child: _ringOverDescription(geometry, reading, isHeld: drag != null),
    );
  }

  Widget _ringOverDescription(
    TimerDialGeometry geometry,
    TimerReading reading, {
    required bool isHeld,
  }) {
    final visibility = isHeld ? widget.visibility.whileHeld : widget.visibility;
    return Column(
      children: [
        SizedBox(height: geometry.above),
        SizedBox.square(
          dimension: geometry.ring,
          child: MovieTimerRing(
            widget.playback,
            reading: reading,
            visibility: visibility,
            isHeld: isHeld,
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: geometry.below + _kept(isHeld),
          ),
          child: Center(child: _description(reading, visibility)),
        ),
      ],
    );
  }

  // Dragging past a scare with a shorter description would otherwise scroll
  // the ring from under the finger. The offset is negative while iOS bounces
  // back from a pull past the top.
  double _kept(bool isHeld) =>
      isHeld && _scroll.hasClients ? max(0, _scroll.offset) : 0;

  static Widget? _description(
    TimerReading reading,
    TimerVisibility visibility,
  ) {
    final description = reading.nextJumpScare?.description ?? '';
    if (!visibility.showsDescription || description.trim().isEmpty) return null;
    return Padding(
      padding: MovieTimerDial.sides,
      child: NextScareDetails(description),
    );
  }
}
