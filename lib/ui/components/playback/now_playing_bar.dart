import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_title_block.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_value.dart';
import 'package:scaredy_cat/ui/components/screen_parts/announce_if_current.dart';
import 'package:scaredy_cat/ui/formatting/playback/now_playing_semantics_label.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A glanceable bar for the movie that is playing: its title and the time to
/// the next jump scare. Its ring pauses and resumes the movie, and a tap
/// anywhere else on it opens the movie.
///
/// It takes no jump scares, so it can never show a description.
class NowPlayingBar extends StatefulWidget {
  const NowPlayingBar({
    required this.title,
    required this.phase,
    required this.countdown,
    required this.scareFilter,
    required this.progress,
    required this.onTap,
    required this.onTogglePlayback,
    this.gapBelow = AppSpacing.dockGap,
    super.key,
  });

  final String title;
  final PlaybackPhase phase;

  /// Null when no jump scare is left.
  final ScareCountdown? countdown;

  /// Which scares the countdown runs to, so the label can say so.
  final ScareFilter scareFilter;

  /// How far the movie is, from 0 to 1, for the ring.
  final double progress;
  final VoidCallback onTap;

  /// Null once the movie has finished, which leaves the ring a decoration.
  final VoidCallback? onTogglePlayback;

  /// The bar's margin below it: the gap to the tab bar, or none where it's
  /// the only bar.
  final double gapBelow;

  /// The [gapBelow] for a bar with no tab bar under it.
  static const double noGap = AppSpacing.none;

  @override
  State<NowPlayingBar> createState() => _NowPlayingBarState();
}

class _NowPlayingBarState extends State<NowPlayingBar> {
  static final _radius = BorderRadius.circular(AppRadius.capsule);
  static const _contentPadding = EdgeInsetsDirectional.only(
    start: AppNowPlayingLayout.nowPlayingStart,
    end: AppNowPlayingLayout.nowPlayingEnd,
  );
  static const _textPadding = EdgeInsets.symmetric(
    vertical: AppNowPlayingLayout.nowPlayingVertical,
  );

  double get _edge => GlassTint.accent.edgeIn(AppLook.of(context)).width;

  String get _label => _labelOf(widget);

  static String _labelOf(NowPlayingBar bar) =>
      PlaybackPhaseLabel.of(bar.phase, scareFilter: bar.scareFilter);

  // Announced by hand rather than as a live region, which would read the
  // whole bar every second.
  @override
  void didUpdateWidget(NowPlayingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_labelOf(oldWidget) != _label) announceIfCurrent(context, _label);
  }

  // The bar owns its margin, so a hidden bar leaves no gap behind.
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.dockEdge,
      AppSpacing.floatingBarGap,
      AppSpacing.dockEdge,
      widget.gapBelow,
    ),
    child: Semantics(
      container: true,
      button: true,
      label: NowPlayingSemanticsLabel.of(
        title: widget.title,
        phase: widget.phase,
        countdown: widget.countdown,
        scareFilter: widget.scareFilter,
      ),
      onTap: widget.onTap,
      child: GlassSurface(
        borderRadius: _radius,
        tint: GlassTint.accent,
        onTap: widget.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppNowPlayingLayout.nowPlayingBarHeight,
          ),
          child: _content(),
        ),
      ),
    ),
  );

  // Padded inside the edge, as CSS pads inside a border. The toggle's box
  // fills a 58 dp bar, so only the text and the value are padded vertically.
  Widget _content() => Padding(
    padding: _contentPadding + EdgeInsetsDirectional.all(_edge),
    child: Row(
      spacing: AppNowPlayingLayout.nowPlayingGap,
      children: [
        NowPlayingToggle(
          progress: widget.progress,
          isPlaying: widget.phase != PlaybackPhase.paused,
          onPressed: widget.onTogglePlayback,
        ),
        Expanded(
          child: _padded(
            NowPlayingTitleBlock(label: _label, title: widget.title),
          ),
        ),
        _padded(
          NowPlayingValue(phase: widget.phase, countdown: widget.countdown),
        ),
      ],
    ),
  );

  // The bar's own label already says what the text and the value show.
  static Widget _padded(Widget child) => ExcludeSemantics(
    child: Padding(padding: _textPadding, child: child),
  );
}
