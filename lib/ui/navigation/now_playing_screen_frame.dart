import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/navigation/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/now_playing_slot.dart';

/// The frame of a pushed screen with no tab bar: the background, [child]
/// scrolling under the bottom fade, and the now-playing bar at the bottom.
class NowPlayingScreenFrame extends StatelessWidget {
  const NowPlayingScreenFrame({required this.child, super.key});

  /// The scrolling content. It ends with the bottom inset as padding, which
  /// counts the now-playing bar because the body extends behind it.
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: ScreenBackground(
      child: Stack(fit: StackFit.expand, children: [child, const BottomFade()]),
    ),
    // There is no tab bar, so the now-playing bar sits where it would.
    bottomNavigationBar: const FloatingBottomBar(
      child: NowPlayingSlot(gapBelow: NowPlayingBar.noGap),
    ),
  );
}
