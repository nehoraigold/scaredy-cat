import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_aware_bottom_fade.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';

/// The frame of a pushed screen with no tab bar: the background, the
/// content scrolling under a [ScrollAwareBottomFade], and the now-playing
/// bar at the bottom. The content must be a single scroll view, whose scroll
/// notifications drive the fade.
class NowPlayingScreenFrame extends StatelessWidget {
  const NowPlayingScreenFrame({
    required this.builder,
    this.ownMovie,
    super.key,
  });

  /// Builds the scrolling content. It ends with its context's bottom inset
  /// as padding. That context is below the Scaffold, whose extended body
  /// counts the now-playing bar in the inset; the screen's own doesn't.
  final WidgetBuilder builder;

  /// See [NowPlayingSlot.ownMovie].
  final Movie? ownMovie;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: ScreenBackground(
      child: ScrollAwareBottomFade(child: Builder(builder: builder)),
    ),
    // There is no tab bar, so the now-playing bar sits where it would.
    bottomNavigationBar: FloatingBottomBar(
      child: NowPlayingSlot(gapBelow: NowPlayingBar.noGap, ownMovie: ownMovie),
    ),
  );
}
