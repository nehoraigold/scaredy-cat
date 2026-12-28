import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/navigation/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/now_playing_slot.dart';

/// The frame of a pushed screen with no tab bar: the background, the
/// content scrolling under the bottom fade, and the now-playing bar at the
/// bottom.
class NowPlayingScreenFrame extends StatelessWidget {
  const NowPlayingScreenFrame({required this.builder, super.key});

  /// Builds the scrolling content. It ends with its context's bottom inset
  /// as padding. That context is below the Scaffold, whose extended body
  /// counts the now-playing bar in the inset; the screen's own doesn't.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: ScreenBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Builder(builder: builder),
          const BottomFade(),
        ],
      ),
    ),
    // There is no tab bar, so the now-playing bar sits where it would.
    bottomNavigationBar: const FloatingBottomBar(
      child: NowPlayingSlot(gapBelow: NowPlayingBar.noGap),
    ),
  );
}
