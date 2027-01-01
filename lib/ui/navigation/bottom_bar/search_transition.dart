import 'package:scaredy_cat/ui/theme/app_search_motion.dart';

/// How visible each part of the bottom bar is at one moment between search
/// closed and open, and which parts are there at all.
final class SearchTransition {
  const SearchTransition(this.progress, {required this.isOpen});

  /// From closed (0) to open (1).
  final double progress;

  /// Whether search is open or opening, rather than closed or closing.
  final bool isOpen;

  double get closeGlyphOpacity =>
      AppSearchMotion.closeGlyphIn.transform(progress);

  double get fieldOpacity => AppSearchMotion.fieldIn.transform(progress);

  double get textOpacity => AppSearchMotion.textIn.transform(progress);

  /// The opacity of the tab bar and the now-playing bar.
  double get closedBarsOpacity =>
      1 - AppSearchMotion.closedBarsOut.transform(progress);

  bool get hasField => isOpen || progress > 0;

  /// Whether the tab bar and the now-playing bar are there.
  bool get hasClosedBars => !isOpen || progress < 1;
}
