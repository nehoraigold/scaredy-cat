import 'package:material_ui/material_ui.dart';

/// The tab pages side by side, scrolled so the page position [shown] (0 = the
/// first page) fills the box. Every page stays mounted; one that is fully off
/// screen is offstage, so it can't be tapped or read and keeps its state, and
/// its tickers are off.
class TabPageStack extends StatelessWidget {
  const TabPageStack({required this.pages, required this.shown, super.key});

  final List<Widget> pages;
  final double shown;

  @override
  Widget build(BuildContext context) {
    final towardEnd = switch (Directionality.of(context)) {
      TextDirection.ltr => 1.0,
      TextDirection.rtl => -1.0,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var index = 0; index < pages.length; index++)
          _page(index, (index - shown) * towardEnd),
      ],
    );
  }

  // [offset] is in page widths, positive to the right. The same widgets wrap
  // every page whatever its offset, so moving never remounts one.
  Widget _page(int index, double offset) {
    final isOnScreen = offset.abs() < 1;
    return KeyedSubtree(
      key: ValueKey(index),
      child: Offstage(
        offstage: !isOnScreen,
        child: TickerMode(
          enabled: isOnScreen,
          child: FractionalTranslation(
            translation: Offset(offset, 0),
            child: pages[index],
          ),
        ),
      ),
    );
  }
}
