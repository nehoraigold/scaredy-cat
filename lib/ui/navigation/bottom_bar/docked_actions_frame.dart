import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The frame of a pushed screen whose buttons float over its scrolling
/// content. It has no now-playing bar, so the buttons are the only thing at
/// the bottom.
class DockedActionsFrame extends StatelessWidget {
  const DockedActionsFrame({
    required this.header,
    required this.content,
    required this.actions,
    super.key,
  });

  /// Above [content], and scrolls with it.
  final Widget header;
  final Widget content;

  /// The buttons, [AppSpacing.dockEdge] from the sides.
  final Widget actions;

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    0,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: ScreenBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Builder(builder: _scrolling),
          const BottomFade(),
        ],
      ),
    ),
    bottomNavigationBar: FloatingBottomBar(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.dockEdge),
        child: actions,
      ),
    ),
  );

  // Its [context] is below the Scaffold, whose extended body counts the
  // buttons in the bottom inset, so the content's end scrolls clear of them.
  Widget _scrolling(BuildContext context) => SafeArea(
    bottom: false,
    child: SingleChildScrollView(
      padding: _padding.copyWith(bottom: scrollEndClearance(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, content],
      ),
    ),
  );
}
